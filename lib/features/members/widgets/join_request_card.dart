import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:palvo/core/widgets/app_card.dart';
import 'package:palvo/core/widgets/custom_button.dart';
import 'package:palvo/core/widgets/status_pill.dart';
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
    final palette = context.palette;
    final note = request.note;

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: request.color,
                child: Text(
                  request.initial,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      request.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: palette.textPrimary,
                      ),
                    ),
                    Text(
                      _subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: palette.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (request.isOutsideDomain(emailDomain)) ...[
            const SizedBox(height: 12),
            StatusPill(
              label: '${AppConstants.emailOutside} @$emailDomain',
              tone: PillTone.amber,
              icon: LucideIcons.triangleAlert,
            ),
          ],
          const SizedBox(height: 12),
          if (note != null)
            // The join note, quoted.
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: palette.surfaceMuted,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '\u201C$note\u201D',
                style: TextStyle(
                  fontSize: 14,
                  height: 1.45,
                  color: palette.textPrimary,
                ),
              ),
            )
          else
            Text(
              AppConstants.noNoteAdded,
              style: TextStyle(
                fontSize: 13,
                fontStyle: FontStyle.italic,
                color: palette.textMuted,
              ),
            ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: CustomButton(
                  label: AppConstants.decline,
                  height: 48,
                  onPressed: busy ? null : onDecline,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: CustomButton.primary(
                  icon: LucideIcons.check,
                  label: AppConstants.verify,
                  height: 48,
                  isLoading: busy,
                  onPressed: onVerify,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
