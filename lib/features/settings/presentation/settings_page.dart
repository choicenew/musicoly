import 'package:flutter/material.dart';
import 'package:pyro_music/core/design/tactile_widgets.dart';
import 'package:pyro_music/features/settings/presentation/widgets/settings_section.dart';
import 'package:pyro_music/generated/app_localizations.dart';

/// 应用设置页面
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;
    final bg = TactilePalette.paper(brightness);
    final ink = TactilePalette.ink(brightness);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        surfaceTintColor: Colors.transparent,
        title: Text(
          l10n.settings,
          style: TextStyle(fontWeight: FontWeight.w800, color: ink),
        ),
      ),
      body: const SettingsSection(),
    );
  }
}
