import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../blocs/update_cubit.dart';
import '../l10n/app_localizations.dart';
import '../services/app_update_service.dart';
import '../theme/design_system.dart';
import '../theme/qima_colors.dart';

/// A Home card that says the App Store has a newer version, opens its page
/// on tap, and can be dismissed for that version. Builds nothing where no
/// update is offered, which is everywhere but iOS and macOS.
class UpdateAvailableCard extends StatelessWidget {
  /// For tests: how the store page is opened, and the cubit that checks.
  final Future<void> Function(Uri url)? open;
  final UpdateCubit? cubit;

  const UpdateAvailableCard({super.key, this.open, this.cubit});

  static Future<void> _launch(Uri url) async {
    await launchUrl(url, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final own = cubit;
    return BlocProvider<UpdateCubit>(
      create: (_) => (own ?? UpdateCubit(service: AppUpdateService()))..check(),
      child: _Card(open: open ?? _launch),
    );
  }
}

class _Card extends StatelessWidget {
  final Future<void> Function(Uri url) open;

  const _Card({required this.open});

  @override
  Widget build(BuildContext context) => BlocBuilder<UpdateCubit, AppUpdate?>(
        builder: (context, update) {
          if (update == null) return const SizedBox.shrink();
          final l10n = AppLocalizations.of(context)!;
          final colors = context.colors;
          return Padding(
            padding: const EdgeInsets.only(bottom: DS.spaceMD),
            child: DSCard(
              key: const ValueKey('updateAvailable'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.system_update_alt, color: colors.brandText),
                      const SizedBox(width: DS.spaceSM),
                      Expanded(
                        child: Text(
                          l10n.updateAvailableTitle(update.version),
                          style: TextStyle(color: colors.textPrimary, fontSize: 15, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: DS.spaceXS),
                  Text(l10n.updateAvailableBody, style: TextStyle(color: colors.textSecondary, fontSize: 13)),
                  const SizedBox(height: DS.spaceSM),
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: DS.spaceSM,
                    children: [
                      TextButton(
                        key: const ValueKey('updateDismiss'),
                        onPressed: () => context.read<UpdateCubit>().dismiss(),
                        child: Text(l10n.updateAvailableLater),
                      ),
                      FilledButton(
                        key: const ValueKey('updateOpen'),
                        onPressed: () => open(update.storeUrl),
                        child: Text(l10n.updateAvailableOpen),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      );
}
