// Test nạp gói đóng kèm vào SQLite.
// Dùng database trong RAM (NativeDatabase.memory) nên chạy nhanh, không để lại file.
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gplx_app/core/database/app_database.dart';
import 'package:gplx_app/core/sync/sync_service.dart';
import 'package:gplx_app/data/repositories/catalog_repository.dart';
import 'package:gplx_app/domain/exam_generator.dart';

void main() {
  // cần để đọc được file assets trong test
  TestWidgetsFlutterBinding.ensureInitialized();
  // mỗi test tạo 1 database mới, tắt cảnh báo "mở nhiều database" của drift
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  late CatalogRepository catalog;
  late SyncService sync;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    catalog = CatalogRepository(db);
    sync = SyncService(catalog: catalog);
  });

  tearDown(() => db.close());

  test('lần đầu mở app nạp được 600 câu từ gói đóng kèm', () async {
    expect(await catalog.catalogVersion(), 0); // chưa có gì

    final loaded = await sync.ensureBundledCatalog();

    expect(loaded, isTrue);
    expect(await catalog.catalogVersion(), 3);
    expect(await catalog.countQuestions(), 600);
    expect((await catalog.categories()).length, 6);
    expect((await catalog.licenseClasses()).map((l) => l.code), [
      'A1',
      'A',
      'B',
    ]);
  });

  test('mở app lần 2 thì không nạp lại', () async {
    await sync.ensureBundledCatalog();
    expect(await sync.ensureBundledCatalog(), isFalse);
    expect(await catalog.countQuestions(), 600);
  });

  test(
    'máy có dữ liệu cũ hơn gói đóng kèm (vừa cập nhật app) thì nạp lại',
    () async {
      // giả lập máy đang có dữ liệu version 1 của bản app cũ
      await db.setMeta('catalogVersion', '1');

      expect(await sync.ensureBundledCatalog(), isTrue);
      expect(await catalog.catalogVersion(), 3);
      expect(await catalog.countQuestions(), 600);
    },
  );

  test('câu hỏi đọc ra đúng dữ liệu (đáp án, ảnh, hạng bằng)', () async {
    await sync.ensureBundledCatalog();

    // câu 303 "Biển nào cấm máy kéo?" có ảnh 3 biển báo
    final q = await catalog.questionById('00000000000000000000012f');
    expect(q, isNotNull);
    expect(q!.number, 303);
    expect(q.options.length, 4);
    expect(q.correctKey, '2');
    expect(q.imageRef, 'asset:images/q_303.webp');
    expect(q.licenseClasses, ['A1', 'A', 'B']);
  });

  test('lọc câu theo hạng: hạng A1 không có câu chỉ dành cho hạng B', () async {
    await sync.ensureBundledCatalog();

    final a1 = await catalog.questionsForClass('A1');
    final b = await catalog.questionsForClass('B');
    expect(a1.every((q) => q.licenseClasses.contains('A1')), isTrue);
    // hạng A1, A dùng 250 câu chọn từ bộ 600 câu (Công văn 2262)
    expect(a1.length, 250);
    expect(b.length, 600);
  });

  test('sinh được đề thi A1 từ dữ liệu trong máy', () async {
    await sync.ensureBundledCatalog();

    final a1 = (await catalog.licenseClass('A1'))!;
    final questions = await catalog.questionsForClass('A1');
    final exam = generateExam(questions, a1.config, 'A1', seededRandom(1));

    expect(exam.questions.length, a1.config.totalQuestions); // 25 câu
    // đúng 1 câu điểm liệt của hạng A1
    expect(exam.questions.where((q) => q.isCriticalFor('A1')).length, 1);
  });

  test('điểm liệt theo hạng: A1 có 20 câu, B có 60 câu', () async {
    await sync.ensureBundledCatalog();

    final a1 = await catalog.questionsForClass('A1');
    final b = await catalog.questionsForClass('B');
    expect(a1.where((q) => q.isCriticalFor('A1')).length, 20);
    expect(b.where((q) => q.isCriticalFor('B')).length, 60);

    // câu 87 là điểm liệt với hạng B nhưng là câu thường với hạng A1
    final q87 = a1.firstWhere((q) => q.number == 87);
    expect(q87.isCriticalFor('B'), isTrue);
    expect(q87.isCriticalFor('A1'), isFalse);
  });

  test('đề A1 không bao giờ lấy câu chỉ là điểm liệt của hạng B', () async {
    await sync.ensureBundledCatalog();

    final a1 = (await catalog.licenseClass('A1'))!;
    final questions = await catalog.questionsForClass('A1');
    for (var seed = 1; seed <= 30; seed++) {
      final exam = generateExam(questions, a1.config, 'A1', seededRandom(seed));
      final critical = exam.questions.where((q) => q.isCriticalFor('A1'));
      expect(critical.length, 1);
      expect(exam.slotOf[critical.first.number], 1); // nằm ở slot điểm liệt
    }
  });
}
