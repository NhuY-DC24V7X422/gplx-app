import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

// Lần nhắc kế tiếp: hôm nay lúc hour:minute, nếu giờ đó đã qua thì sang ngày mai.
// Tách thành hàm riêng để viết test được (không cần điện thoại).
tz.TZDateTime nextReminderTime(tz.TZDateTime now, int hour, int minute) {
  var next = tz.TZDateTime(
    now.location,
    now.year,
    now.month,
    now.day,
    hour,
    minute,
  );
  if (!next.isAfter(now)) next = next.add(const Duration(days: 1));
  return next;
}

// Buổi trong ngày, hiện kèm giờ nhắc cho dễ thấy chọn nhầm sáng/tối (vd 10:11 sáng)
String partOfDay(int hour) {
  if (hour < 11) return 'sáng';
  if (hour < 13) return 'trưa';
  if (hour < 18) return 'chiều';
  return 'tối';
}

// Nhắc học mỗi ngày bằng thông báo cục bộ:
// chính điện thoại hẹn giờ và hiện thông báo nên không cần mạng.
class ReminderService {
  ReminderService([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;

  static const _id = 1; // app chỉ có 1 lịch nhắc nên dùng 1 mã cố định
  bool _ready = false;

  // Chuẩn bị 1 lần: nạp dữ liệu múi giờ, đặt giờ Việt Nam, khởi tạo thư viện
  Future<void> _init() async {
    if (_ready) return;
    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Ho_Chi_Minh'));
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
    );
    _ready = true;
  }

  // Bật nhắc học lúc hour:minute mỗi ngày.
  // Trả về false nếu người dùng không cho phép hiện thông báo.
  Future<bool> turnOn(int hour, int minute) async {
    await _init();

    // Android 13 trở lên phải xin quyền hiện thông báo
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final allowed = await android?.requestNotificationsPermission() ?? true;
    if (!allowed) return false;

    await _schedule(hour, minute);
    return true;
  }

  // Đặt lại lịch nhắc khi mở app.
  // Android xóa hết lịch hẹn của app khi bị "Buộc dừng" hoặc cài đè bản mới,
  // nên mỗi lần mở app đặt lại cho chắc. Không hỏi quyền ở đây
  // (chưa có quyền thì thôi, người dùng tự bật lại ở tab Cá nhân).
  Future<void> restore(int hour, int minute) async {
    await _init();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final allowed = await android?.areNotificationsEnabled() ?? true;
    if (!allowed) return;
    await _schedule(hour, minute);
  }

  // Xóa lịch cũ (nếu có) rồi đặt lịch mới lúc hour:minute mỗi ngày
  Future<void> _schedule(int hour, int minute) async {
    await _plugin.cancel(id: _id);
    await _plugin.zonedSchedule(
      id: _id,
      title: 'Đến giờ ôn thi rồi!',
      body: 'Vào học vài câu để giữ chuỗi ngày học nhé.',
      scheduledDate: nextReminderTime(
        tz.TZDateTime.now(tz.local),
        hour,
        minute,
      ),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_reminder',
          'Nhắc học hằng ngày',
          channelDescription: 'Thông báo nhắc ôn thi vào giờ bạn chọn',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      // nhắc đúng giờ, kể cả khi máy đang ở chế độ nghỉ
      // (cần quyền USE_EXACT_ALARM khai báo trong AndroidManifest.xml)
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      // chỉ so giờ và phút -> lặp lại mỗi ngày
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  // Tắt nhắc học
  Future<void> turnOff() async {
    await _init();
    await _plugin.cancel(id: _id);
  }
}