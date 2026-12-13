import 'package:flutter/material.dart';

/// Kunci global agar interceptor Dio (di luar widget) bisa berpindah halaman,
/// misalnya saat sesi berakhir.
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class AppRoutes {
  AppRoutes._();

  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String newPassword = '/new-password';
  static const String home = '/home';
  static const String menu = '/menu';
  static const String cart = '/cart';

  /// Tab Orders dan Profile di MainShellPage (dipakai tombol dari chatbot).
  static const String orders = '/orders';
  static const String profile = '/profile';
}
