import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers.dart';

// Khóa của ScaffoldMessenger gốc: dùng để hiện SnackBar ở bất kỳ màn hình nào,
// kể cả khi màn hình gọi (vd Splash) đã bị thay bằng màn khác.
final scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

// đang kiểm tra thì không kiểm tra chồng thêm lần nữa
bool _checking = false;

// Hỏi máy chủ có dữ liệu mới không. Có thì tải về, làm mới các màn hình
// đang hiện dữ liệu cũ và báo cho người dùng biết.
// Mất mạng / máy chủ tắt thì bỏ qua, vẫn học bằng dữ liệu trong máy.
Future<void> checkUpdateAndNotify(Ref ref) async {
  if (_checking) return;
  _checking = true;
  try {
    final changed = await ref.read(syncServiceProvider).checkForUpdate();
    if (changed == 0) return;

    // dữ liệu trong SQLite đã đổi -> bắt các provider đọc lại
    ref.invalidate(classQuestionsProvider);
    ref.invalidate(licenseClassesProvider);
    ref.invalidate(trafficSignsProvider);
    ref.invalidate(penaltiesProvider);
    ref.invalidate(catalogVersionProvider);

    final version = await ref.read(catalogRepositoryProvider).catalogVersion();
    scaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(
        content: Text(
          'Đã cập nhật dữ liệu mới (phiên bản $version, $changed mục thay đổi)',
        ),
        duration: const Duration(seconds: 4),
      ),
    );
  } catch (_) {
    // không có mạng hoặc máy chủ lỗi -> lần sau mở app kiểm tra lại
  } finally {
    _checking = false;
  }
}

// Provider gọi kiểm tra cập nhật. Dùng provider để có `Ref` gọi được ở cả
// màn hình (WidgetRef) lẫn chỗ khác: ref.read(updateCheckProvider)()
final updateCheckProvider = Provider<Future<void> Function()>((ref) {
  return () => checkUpdateAndNotify(ref);
});
