import 'package:flutter/material.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/core/theme/app_colors.dart';
import 'package:palvo/core/utils/time_ago.dart';
import 'package:palvo/features/members/models/join_request.dart';

class JoinRequestCard extends StatelessWidget {
  final JoinRequest request;

  /// The space's work email domain, to flag emails outside it.
  final String? emailDomain;

  /// True while a verify/decline call for this request is in flight.
  final bool busy;
  final VoidCallback onDecline;
  final VoidCallback onVerify;

  const JoinRequestCard({
    super.key,
    required this.request,
    this.emailDomain,
    this.busy = false,
    required this.onDecline,
    required this.onVerify,
  });

  static const _text = Color(0xFF111729);
  static const _muted = Color(0xFF64748B);

  String get _subtitle {
    final asked = '${AppConstants.asked} ${timeAgo(request.requestedAt)}';
    final label = request.inviteLabel;
    return label == null ? asked : '$asked · invite "$label"';
  }

  @override
  Widget build(BuildContext context) {
    final note = request.note;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: request.color,
                child: Text(
                  request.initial,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      request.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: _text,
                      ),
                    ),
                    Text(
                      _subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14, color: _muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (request.isOutsideDomain(emailDomain)) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '${AppConstants.emailOutside} @$emailDomain',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF92400E),
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),
          if (note != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF0F5),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                note,
                style: const TextStyle(fontSize: 17, height: 1.4, color: _text),
              ),
            )
          else
            const Text(
              AppConstants.noNoteAdded,
              style: TextStyle(
                fontSize: 16,
                fontStyle: FontStyle.italic,
                color: _muted,
              ),
            ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: busy ? null : onDecline,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _text,
                    minimumSize: const Size.fromHeight(52),
                    side: const BorderSide(color: Color(0xFFE5E7EB)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: const Text(AppConstants.decline),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: FilledButton(
                  onPressed: busy ? null : onVerify,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: busy
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.white,
                          ),
                        )
                      : const Text(AppConstants.verify),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
