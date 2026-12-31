import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../models/app_language.dart';
import '../theme/app_theme.dart';
import '../widgets/app_state_scope.dart';
import '../widgets/kadhora_ornament.dart';
import '../widgets/section_header.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _confirmReset(BuildContext context) async {
    final state = AppStateScope.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(state.strings.settingsReset),
        content: const Text(
          'This will clear all bookmarks, completed stories, and reading progress stored on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await state.resetReadingData();
    }
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final state = AppStateScope.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log out'),
        content: const Text(
          'You will be signed out of your current reader session. Your saved stories remain safe on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await state.signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final strings = state.strings;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardColor = isDark ? KadhoraColors.darkCard : KadhoraColors.cardWhite;
    final borderColor =
        isDark ? KadhoraColors.darkBorder : KadhoraColors.borderParchment;

    Widget framedCard(Widget child) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: borderColor),
          boxShadow: isDark ? null : KadhoraColors.softShadow,
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          clipBehavior: Clip.antiAlias,
          child: child,
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.navSettings, style: theme.textTheme.titleLarge),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
        children: [
          SectionHeader(
            title: strings.settingsLanguage,
            padding: const EdgeInsets.only(bottom: 10),
          ),
          framedCard(
            Padding(
              padding: const EdgeInsets.all(14),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final lang in AppLanguage.supported)
                    ChoiceChip(
                      label: Text('${lang.nativeName} (${lang.name})'),
                      selected: state.languageCode == lang.code,
                      onSelected: (_) => state.setLanguage(lang.code),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          SectionHeader(
            title: strings.settingsAppearance,
            padding: const EdgeInsets.only(bottom: 10),
          ),
          framedCard(
            Padding(
              padding: const EdgeInsets.all(14),
              child: SegmentedButton<ThemeMode>(
                segments: const [
                  ButtonSegment(
                    value: ThemeMode.system,
                    label: Text('System'),
                    icon: Icon(Icons.brightness_auto_outlined),
                  ),
                  ButtonSegment(
                    value: ThemeMode.light,
                    label: Text('Light'),
                    icon: Icon(Icons.light_mode_outlined),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    label: Text('Dark'),
                    icon: Icon(Icons.dark_mode_outlined),
                  ),
                ],
                selected: {state.themeMode},
                onSelectionChanged: (selected) {
                  if (selected.isNotEmpty) {
                    state.setThemeMode(selected.first);
                  }
                },
              ),
            ),
          ),
          const SizedBox(height: 24),

          SectionHeader(
            title: strings.settingsReaderText,
            padding: const EdgeInsets.only(bottom: 10),
          ),
          framedCard(
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text('A', style: TextStyle(fontSize: 14)),
                      Expanded(
                        child: Slider(
                          value: state.fontScale,
                          min: AppConstants.minFontScale,
                          max: AppConstants.maxFontScale,
                          divisions: 6,
                          label: '${(state.fontScale * 100).round()}%',
                          onChanged: state.setFontScale,
                        ),
                      ),
                      const Text(
                        'A',
                        style: TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Preview: Ancient stories carry timeless wisdom across generations.',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontSize: 15 * state.fontScale,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const KadhoraOrnamentDivider(
            padding: EdgeInsets.symmetric(vertical: 18),
          ),

          if (state.currentUser != null) ...[
            const SectionHeader(
              title: 'Reader Account',
              padding: EdgeInsets.only(bottom: 10),
            ),
            framedCard(
              Column(
                children: [
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor: KadhoraColors.parchment,
                      foregroundColor: KadhoraColors.templeCrimson,
                      child: Text(
                        state.currentUser!.name.isNotEmpty
                            ? state.currentUser!.name[0].toUpperCase()
                            : 'K',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                    title: Text(state.currentUser!.name),
                    subtitle: Text(state.currentUser!.email),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(
                      Icons.logout_rounded,
                      color: KadhoraColors.templeCrimson,
                    ),
                    title: const Text(
                      'Log out',
                      style: TextStyle(
                        color: KadhoraColors.templeCrimson,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onTap: () => _confirmLogout(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],

          SectionHeader(
            title: strings.settingsAbout,
            padding: const EdgeInsets.only(bottom: 10),
          ),
          framedCard(
            Column(
              children: [
                const ListTile(
                  leading: KadhoraBrandMark(size: 38),
                  title: Text(AppConstants.appName),
                  subtitle: Text(AppConstants.appTagline),
                ),
                const Divider(height: 1),
                const ListTile(
                  leading: Icon(Icons.verified_outlined,
                      color: KadhoraColors.terracottaOchre),
                  title: Text('Application ID'),
                  subtitle: Text(AppConstants.applicationId),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.translate_rounded,
                      color: KadhoraColors.terracottaOchre),
                  title: const Text('Collection'),
                  subtitle: Text(
                    '${state.allStories.length} Indian folk stories · ${AppLanguage.supported.length} languages · v${AppConstants.version}',
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.restore_rounded,
                      color: KadhoraColors.templeCrimson),
                  title: Text(
                    strings.settingsReset,
                    style: const TextStyle(
                      color: KadhoraColors.templeCrimson,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () => _confirmReset(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
