import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:theme_aesthetic_protocol/theme_aesthetic_protocol.dart';
import 'package:theme_aesthetic_ui/theme_aesthetic_ui.dart';
import 'package:pyro_music/features/settings/providers/user_preferences_provider.dart';
import 'package:pyro_music/presentation/widgets/color_scheme_picker_dialog.dart';
import 'package:pyro_music/generated/app_localizations.dart';

class AppearanceSettings extends ConsumerWidget {
  const AppearanceSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preferencesAsync = ref.watch(userPreferencesProvider);
    final l10n = AppLocalizations.of(context);
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: preferencesAsync.when(
          data: (preferences) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ListTile(
                title: Text(l10n.theme),
                subtitle: Text(l10n.choose_theme_mode),
                trailing: DropdownButton<ThemeMode>(
                  value: preferences.themeMode,
                  items: [
                    DropdownMenuItem(
                      value: ThemeMode.system,
                      child: Text(l10n.follow_system),
                    ),
                    DropdownMenuItem(
                      value: ThemeMode.light,
                      child: Text(l10n.light_mode),
                    ),
                    DropdownMenuItem(
                      value: ThemeMode.dark,
                      child: Text(l10n.dark_mode),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      ref.read(userPreferencesProvider.notifier).setThemeMode(value);
                    }
                  },
                ),
              ),
              SwitchListTile(
                title: Text(l10n.amoled_mode),
                subtitle: Text(l10n.amoled_mode_description),
                value: preferences.amoledDark,
                onChanged: (value) {
                  ref.read(userPreferencesProvider.notifier).setAmoledDark(value);
                },
              ),
              SwitchListTile(
                title: Text(l10n.sync_album_color),
                subtitle: Text(l10n.sync_album_color_description),
                value: preferences.albumColorSync,
                onChanged: (value) {
                  ref.read(userPreferencesProvider.notifier).setAlbumColorSync(value);
                },
              ),
              ListTile(
                title: Text(l10n.accent_color),
                subtitle: Text(l10n.choose_accent_color),
                trailing: ColorChip(
                  color: preferences.accentColor,
                  onPressed: () => showDialog(
                    context: context,
                    builder: (context) => const ColorSchemePickerDialog(),
                  ),
                ),
              ),
              const Divider(height: 24),
              ThemeSwitcherUI(
                currentTokens: AestheticTokens(
                  preset: preferences.amoledDark
                      ? AestheticPreset.darkOLED
                      : AestheticPreset.macOSGlass,
                  primaryColor: preferences.accentColor,
                  backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                  surfaceColor: Theme.of(context).colorScheme.surface,
                ),
                onPresetSelected: (preset) {
                  debugPrint('AppearanceSettings: selected preset $preset');
                  final notifier = ref.read(userPreferencesProvider.notifier);
                  if (preset == AestheticPreset.darkOLED) {
                    notifier.setThemeMode(ThemeMode.dark);
                    notifier.setAmoledDark(true);
                  } else if (preset == AestheticPreset.minimalWeb) {
                    notifier.setAmoledDark(false);
                    notifier.setThemeMode(ThemeMode.light);
                  } else {
                    notifier.setAmoledDark(false);
                  }
                },
                onMoodSelected: (mood) {
                  debugPrint('AppearanceSettings: selected mood $mood');
                  final moodColors = <MoodType, Color>{
                    MoodType.chill: const Color(0xFF38BDF8),
                    MoodType.energetic: const Color(0xFFF43F5E),
                    MoodType.melancholy: const Color(0xFF6366F1),
                    MoodType.focus: const Color(0xFF10B981),
                    MoodType.warm: const Color(0xFFF59E0B),
                    MoodType.midnight: const Color(0xFF8B5CF6),
                    MoodType.vibrant: const Color(0xFFEC4899),
                  };
                  final color = moodColors[mood];
                  if (color != null) {
                    ref.read(userPreferencesProvider.notifier).setAccentColor(color);
                  }
                },
                onSeedColorSelected: (color) {
                  debugPrint('AppearanceSettings: selected seed color $color');
                  ref.read(userPreferencesProvider.notifier).setAccentColor(color);
                },
              ),
            ],
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(child: Text('Error: $error')),
        ),
      ),
    );
  }
}

class ColorChip extends StatelessWidget {
  final Color color;
  final VoidCallback onPressed;

  const ColorChip({
    super.key,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.grey),
          ),
        ),
      ),
    );
  }
}
