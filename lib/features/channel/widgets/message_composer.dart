import 'package:flutter/material.dart';
import 'package:palvo/core/theme/app_palette.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/core/theme/app_colors.dart';

/// Rounded text box with a round send button.
class MessageComposer extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final VoidCallback onSend;

  const MessageComposer({
    super.key,
    required this.controller,
    required this.hint,
    required this.onSend,
  });

  @override
  State<MessageComposer> createState() => _MessageComposerState();
}

class _MessageComposerState extends State<MessageComposer> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final canSend = widget.controller.text.trim().isNotEmpty;

    return Container(
      decoration: BoxDecoration(
        color: context.palette.surface,
        border: Border(top: BorderSide(color: context.palette.border)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      child: SafeArea(
        top: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: widget.controller,
                minLines: 1,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                style: TextStyle(
                  fontSize: 17,
                  color: context.palette.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: widget.hint,
                  hintStyle: TextStyle(color: context.palette.textHint),
                  filled: true,
                  fillColor: context.palette.background,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(28),
                    borderSide: BorderSide(color: context.palette.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(28),
                    borderSide: BorderSide(color: context.palette.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(28),
                    borderSide: BorderSide(color: context.palette.primary),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 52,
              height: 52,
              child: IconButton.filled(
                tooltip: AppConstants.send,
                onPressed: canSend ? widget.onSend : null,
                style: IconButton.styleFrom(
                  backgroundColor: context.palette.primary,
                  disabledBackgroundColor: context.palette.primaryDisabled,
                ),
                icon: const Icon(
                  Icons.send_outlined,
                  color: AppColors.white,
                  size: 22,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
