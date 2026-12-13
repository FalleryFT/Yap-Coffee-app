import 'chat_action.dart';

/// Jawaban chatbot setelah penanda tombol dipisahkan dari teksnya.
class ChatAnswer {
  const ChatAnswer({required this.text, this.actions = const []});

  final String text;
  final List<ChatAction> actions;
}

/// Membaca penanda `[[aksi:tujuan|Label]]` yang ditambahkan chat.py di jawaban.
///
/// Backend Node meneruskan teks jawaban apa adanya, jadi penanda sampai ke sini
/// utuh. Penanda dengan tujuan di luar [ChatDestination] dibuang diam-diam.
class ChatActionParser {
  ChatActionParser._();

  /// Jumlah tombol maksimal di satu gelembung.
  static const int maxActions = 3;

  static final RegExp _marker =
      RegExp(r'\[\[aksi:([a-z_]{1,24})\|([^\[\]\n]{1,40})\]\]');

  /// Sisa penanda yang rusak (misalnya terpotong) agar tidak tampil sebagai teks.
  static final RegExp _leftover = RegExp(r'\[\[aksi:[^\]\n]*\]{0,2}');

  static ChatAnswer parse(String raw) {
    final actions = <ChatAction>[];
    final seen = <ChatDestination>{};

    for (final match in _marker.allMatches(raw)) {
      if (actions.length >= maxActions) break;
      final destination = ChatDestination.fromKey(match.group(1)!);
      if (destination == null || !seen.add(destination)) continue;
      final label = match.group(2)!.trim();
      if (label.isEmpty) continue;
      actions.add(ChatAction(destination: destination, label: label));
    }

    final text = raw
        .replaceAll(_marker, '')
        .replaceAll(_leftover, '')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();

    return ChatAnswer(text: text, actions: actions);
  }
}
