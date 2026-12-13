import 'package:flutter/material.dart' show IconData, Icons;

/// Halaman yang boleh dibuka lewat tombol di gelembung chat.
///
/// Ini whitelist: kata kunci yang tidak ada di sini diabaikan, jadi chatbot
/// tidak bisa mengirim tujuan yang tidak dikenal aplikasi.
enum ChatDestination {
  home('home', Icons.home_rounded),
  menu('menu', Icons.coffee_rounded),
  orders('orders', Icons.receipt_long_outlined),
  profile('profile', Icons.person_outline_rounded),
  cart('cart', Icons.shopping_cart_outlined),
  checkout('checkout', Icons.payments_outlined),
  notifications('notifications', Icons.notifications_none_rounded),
  editProfile('edit_profile', Icons.edit_outlined),
  changePassword('change_password', Icons.lock_outline_rounded),
  contactSeller('contact_seller', Icons.chat_outlined),
  instagram('instagram', Icons.camera_alt_outlined);

  const ChatDestination(this.key, this.icon);

  /// Kata kunci yang sama dengan yang ditulis chat.py di penanda `[[aksi:kunci|Label]]`.
  final String key;
  final IconData icon;

  static ChatDestination? fromKey(String key) {
    for (final d in ChatDestination.values) {
      if (d.key == key) return d;
    }
    return null;
  }
}

class ChatAction {
  const ChatAction({required this.destination, required this.label});

  final ChatDestination destination;
  final String label;
}
