import 'package:flutter/material.dart';

import '../theme/design_system.dart';
import '../theme/qima_colors.dart';

/// Small labeled metric: an overline label above a figure. It has no
/// surface of its own — it always sits inside a card, and a second
/// bordered box there would read as a card within a card.
class StatPill extends StatelessWidget {
  final String title;
  final String value;
  final Color? tint;

  /// Shows an info button beside the title. The whole tile takes the tap:
  /// the icon alone is too small a target.
  final VoidCallback? onInfo;

  /// What a screen reader calls the info button.
  final String? infoLabel;

  const StatPill({super.key, required this.title, required this.value, this.tint, this.onInfo, this.infoLabel});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tile = Padding(
      padding: const EdgeInsets.symmetric(vertical: DS.space2XS),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Flexible(
                child: Text(
                  title.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DS.overline(context, color: colors.textTertiary, fontSize: 10, fontWeight: FontWeight.w600),
                ),
              ),
              if (onInfo != null) ...[
                const SizedBox(width: DS.space2XS),
                Icon(Icons.info_outline, size: 13, color: colors.textTertiary),
              ],
            ],
          ),
          const SizedBox(height: 4),
          // One line, shrunk to fit: a long amount (or a currency symbol
          // like "ج.م") must never wrap inside a narrow tile.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              value,
              maxLines: 1,
              style: TextStyle(
                color: tint ?? colors.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
    if (onInfo == null) return tile;
    return Semantics(
      button: true,
      hint: infoLabel,
      child: InkWell(onTap: onInfo, borderRadius: BorderRadius.circular(DS.radiusTile), child: tile),
    );
  }
}
