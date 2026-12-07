import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'router.dart';
import 'theme.dart';
import 'update_check.dart';

// Widget gốc của app: gắn theme, router và ngôn ngữ tiếng Việt.
class GplxApp extends ConsumerStatefulWidget {
  const GplxApp({super.key});

  @override
  ConsumerState<GplxApp> createState() => _GplxAppState();
}

class _GplxAppState extends ConsumerState<GplxApp> {
  // tạo router 1 lần, không tạo lại mỗi lần build
  late final GoRouter _router = buildRouter();

  // Nghe app chuyển nền / quay lại. Mở lại app từ nền (không phải mở mới)
  // thì Splash không chạy, nên kiểm tra dữ liệu mới ở đây.
  late final AppLifecycleListener _lifecycle = AppLifecycleListener(
    onResume: () => ref.read(updateCheckProvider)(),
  );

  @override
  void initState() {
    super.initState();
    _lifecycle; // tạo listener ngay khi app mở
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'GPLX Pro',
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
      scaffoldMessengerKey: scaffoldMessengerKey, // để hiện thông báo cập nhật
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: ThemeMode.system, // theo cài đặt sáng/tối của máy
      // ngôn ngữ: chữ của các widget có sẵn (lịch, nút OK...) hiện tiếng Việt
      locale: const Locale('vi'),
      supportedLocales: const [Locale('vi'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}
