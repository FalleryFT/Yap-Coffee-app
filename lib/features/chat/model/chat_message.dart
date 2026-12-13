import 'chat_action.dart';

enum ChatRole { user, bot }

class ChatMessage {
  const ChatMessage({
    required this.role,
    required this.text,
    this.isError = false,
    this.includeInHistory = true,
    this.actions = const [],
  });

  final ChatRole role;

  /// Teks bersih tanpa penanda tombol, jadi riwayat yang dikirim ke chatbot
  /// tidak pernah memuat `[[aksi:...]]`.
  final String text;
  final bool isError;

  /// Sapaan awal dan pesan galat tidak dikirim sebagai riwayat ke chatbot.
  final bool includeInHistory;

  /// Tombol navigasi di bawah gelembung (hanya untuk jawaban bot).
  final List<ChatAction> actions;

  Map<String, dynamic> toJson() => {
        'peran': role == ChatRole.user ? 'user' : 'bot',
        'isi': text,
      };
}
