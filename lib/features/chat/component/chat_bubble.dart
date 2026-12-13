import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../model/chat_action.dart';
import 'chat_avatar.dart';

class ChatBubble extends StatelessWidget {
  const ChatBubble({
    super.key,
    required this.text,
    required this.isUser,
    this.isError = false,
    this.muted = false,
    this.actions = const [],
    this.onActionTap,
  });

  final String text;
  final bool isUser;
  final bool isError;
  final bool muted;

  /// Tombol navigasi di bawah gelembung bot.
  final List<ChatAction> actions;
  final ValueChanged<ChatAction>? onActionTap;

  static const double _avatarSize = 28;
  static const double _avatarGap = 8;

  Widget _actionButtons() {
    return Padding(
      // Sejajar dengan gelembung, bukan dengan avatar.
      padding: const EdgeInsets.only(left: _avatarSize + _avatarGap, bottom: 4),
      child: Wrap(
        spacing: 8,
        runSpacing: 6,
        children: [
          for (final action in actions)
            OutlinedButton.icon(
              onPressed: () => onActionTap?.call(action),
              icon: Icon(action.destination.icon, size: 18),
              label: Text(
                action.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.espresso,
                backgroundColor: Colors.white,
                side: const BorderSide(color: AppColors.espresso, width: 1),
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                textStyle: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color textColor = isUser
        ? Colors.white
        : isError
            ? AppColors.danger
            : (muted ? AppColors.textMuted : AppColors.textDark);

    final maxBubbleWidth = MediaQuery.of(context).size.width * 0.78;

    final bubble = Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      constraints: BoxConstraints(maxWidth: maxBubbleWidth),
      decoration: BoxDecoration(
        color: isUser ? AppColors.espresso : AppColors.statusBg,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(16),
          topRight: const Radius.circular(16),
          bottomLeft: Radius.circular(isUser ? 16 : 4),
          bottomRight: Radius.circular(isUser ? 4 : 16),
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: textColor,
          height: 1.35,
          fontStyle: muted ? FontStyle.italic : FontStyle.normal,
        ),
      ),
    );

    if (isUser) {
      return Align(alignment: Alignment.centerRight, child: bubble);
    }

    final row = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        const ChatAvatar(size: _avatarSize, bordered: true),
        const SizedBox(width: _avatarGap),
        Flexible(child: bubble),
      ],
    );

    final showActions = actions.isNotEmpty && !isError && !muted;

    return Align(
      alignment: Alignment.centerLeft,
      child: showActions
          ? ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: maxBubbleWidth + _avatarSize + _avatarGap,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [row, _actionButtons()],
              ),
            )
          : row,
    );
  }
}
