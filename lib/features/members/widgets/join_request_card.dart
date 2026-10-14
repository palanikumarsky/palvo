import 'package:flutter/material.dart';
import 'package:palvo/core/theme/app_palette.dart';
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
        color: context.palette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.palette.border),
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
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: context.palette.textPrimary,
                      ),
                    ),
                    Text(
                      _subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        color: context.palette.textMuted,
                      ),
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
                color: context.palette.warningSoft,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '${AppConstants.emailOutside} @$emailDomain',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: context.palette.warning,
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
                color: context.palette.surfaceMuted,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                note,
                style: TextStyle(
                  fontSize: 17,
                  height: 1.4,
                  color: context.palette.textPrimary,
                ),
              ),
            )
          else
            Text(
              AppConstants.noNoteAdded,
              style: TextStyle(
                fontSize: 16,
                fontStyle: FontStyle.italic,
                color: context.palette.textMuted,
              ),
            ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: busy ? null : onDecline,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: context.palette.textPrimary,
                    minimumSize: const Size.fromHeight(52),
                    side: BorderSide(color: context.palette.border),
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
                    backgroundColor: context.palette.primary,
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
