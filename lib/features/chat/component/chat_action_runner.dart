import 'package:flutter/material.dart';

import '../../../core/navigation/app_navigation.dart';
import '../../../core/widgets/app_notification.dart';
import '../../cart/viewmodel/cart_view_model.dart';
import '../../checkout/view/checkout_page.dart';
import '../../home/component/store_links.dart';
import '../../notifications/view/notifications_page.dart';
import '../../profile/model/profile_model.dart';
import '../../profile/view/change_password_page.dart';
import '../../profile/view/edit_profile_page.dart';
import '../../profile/viewmodel/profile_view_model.dart';
import '../model/chat_action.dart';

/// Menjalankan tombol dari gelembung chat.
///
/// Halaman chat dibuka di atas MainShellPage. Tujuan berupa tab (Home, Menu,
/// Orders, Profile) dibuka lewat named route yang membuat ulang shell pada tab
/// yang dituju; tujuan lain dibuka di atas halaman chat seperti biasa.
class ChatActionRunner {
  ChatActionRunner._();

  static Future<void> run(BuildContext context, ChatAction action) async {
    final navigator = Navigator.of(context);

    switch (action.destination) {
      case ChatDestination.home:
        _goToTab(navigator, AppRoutes.home);
      case ChatDestination.menu:
        _goToTab(navigator, AppRoutes.menu);
      case ChatDestination.orders:
        _goToTab(navigator, AppRoutes.orders);
      case ChatDestination.profile:
        _goToTab(navigator, AppRoutes.profile);
      case ChatDestination.cart:
        navigator.pushNamed(AppRoutes.cart);
      case ChatDestination.checkout:
        // Checkout dengan keranjang kosong tidak ada isinya; tampilkan Keranjang.
        if (CartViewModel.instance.items.isEmpty) {
          navigator.pushNamed(AppRoutes.cart);
        } else {
          navigator.push(
            MaterialPageRoute<void>(builder: (_) => const CheckoutPage()),
          );
        }
      case ChatDestination.notifications:
        navigator.push(
          MaterialPageRoute<void>(builder: (_) => const NotificationsPage()),
        );
      case ChatDestination.changePassword:
        navigator.push(
          MaterialPageRoute<bool>(builder: (_) => const ChangePasswordPage()),
        );
      case ChatDestination.editProfile:
        await _openEditProfile(context, navigator);
      case ChatDestination.contactSeller:
        await StoreLinks.openWhatsapp(context);
      case ChatDestination.instagram:
        await StoreLinks.openInstagram(context);
    }
  }

  static void _goToTab(NavigatorState navigator, String route) {
    navigator.pushNamedAndRemoveUntil(route, (route) => false);
  }

  /// Edit Profil butuh data profil, jadi dimuat dulu. Setelah disimpan, tab
  /// Profile dibuka ulang supaya nama dan fotonya langsung ikut berubah.
  static Future<void> _openEditProfile(
    BuildContext context,
    NavigatorState navigator,
  ) async {
    final viewModel = ProfileViewModel();
    await viewModel.load();
    final profile = viewModel.profile;
    viewModel.dispose();

    if (profile == null) {
      if (context.mounted) {
        AppNotification.error(
          context,
          'Profil belum bisa dimuat. Coba lagi sebentar lagi.',
        );
      }
      return;
    }
    if (!context.mounted) return;

    final updated = await navigator.push<ProfileModel>(
      MaterialPageRoute<ProfileModel>(
        builder: (_) => EditProfilePage(profile: profile),
      ),
    );
    if (updated != null) _goToTab(navigator, AppRoutes.profile);
  }
}
