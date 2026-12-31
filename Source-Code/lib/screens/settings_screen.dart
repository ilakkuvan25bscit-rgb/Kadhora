import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../models/app_language.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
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
          'This will clear all bookmarks, completed stories, quiz scores, and reading progress stored on this device.',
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
          'You will be signed out of your current reader session. Your saved stories and quiz progress remain safe on this device.',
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

  Future<void> _editDisplayName(BuildContext context) async {
    final state = AppStateScope.of(context);
    final current = state.currentUser;
    if (current == null) return;

    final controller = TextEditingController(text: current.name);
    final formKey = GlobalKey<FormState>();

    final newName = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit display name'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            validator: (value) => AuthService.validateName(value ?? ''),
            decoration: const InputDecoration(
              labelText: 'Display name',
              prefixIcon: Icon(Icons.person_outline_rounded),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.of(dialogContext).pop(controller.text.trim());
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    controller.dispose();
    if (newName == null || !context.mounted) return;
    final err = await state.updateDisplayName(newName);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(err ?? 'Display name updated to $newName'),
      ),
    );
  }

  Future<void> _syncCache(BuildContext context) async {
    final state = AppStateScope.of(context);
    await state.syncOfflineCache();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Offline cache verified and synchronized.'),
        ),
      );
  }

  String _formatSyncTime(DateTime? dt) {
    if (dt == null) return 'Ready offline (not synced yet)';
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return 'Last synced at $hh:$mm';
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
    final muted = isDark ? KadhoraColors.darkMuted : KadhoraColors.mutedTaupe;
    final primaryAccent =
        isDark ? KadhoraColors.marigoldGold : KadhoraColors.templeCrimson;
    final user = state.currentUser;
    final displayName = user?.name ?? 'Guest Storyteller';
    final displayEmail = user?.email ?? 'Local offline profile';
    final avatarChar =
        displayName.isNotEmpty ? displayName[0].toUpperCase() : 'K';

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
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 38),
        children: [
          // Reader Profile Header Card
          framedCard(
            Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isDark
                          ? KadhoraColors.darkSurface
                          : KadhoraColors.parchment,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: KadhoraColors.marigoldGold,
                        width: 1.8,
                      ),
                    ),
                    child: Text(
                      avatarChar,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: primaryAccent,
                        fontSize: 26,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          displayEmail,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: muted,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? KadhoraColors.darkSurface
                                : KadhoraColors.parchment,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: borderColor),
                          ),
                          child: Text(
                            '${state.activeLanguage.nativeName} · ${state.activeLanguage.name}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: primaryAccent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (user != null)
                    IconButton(
                      tooltip: 'Edit display name',
                      onPressed: () => _editDisplayName(context),
                      icon: const Icon(Icons.edit_outlined),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),

          // Reading Statistics & Quiz Scores
          const SectionHeader(
            title: 'Reading Statistics',
            padding: EdgeInsets.only(bottom: 10),
          ),
          framedCard(
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              child: Row(
                children: [
                  Expanded(
                    child: _StatCell(
                      label: 'Completed',
                      value:
                          '${state.completedIds.length}/${state.allStories.length}',
                    ),
                  ),
                  Container(width: 1, height: 34, color: borderColor),
                  Expanded(
                    child: _StatCell(
                      label: 'Saved',
                      value: '${state.bookmarks.length}',
                    ),
                  ),
                  Container(width: 1, height: 34, color: borderColor),
                  Expanded(
                    child: _StatCell(
                      label: 'Quizzes',
                      value: '${state.quizzesCompletedCount}',
                    ),
                  ),
                  Container(width: 1, height: 34, color: borderColor),
                  Expanded(
                    child: _StatCell(
                      label: 'Quiz Score',
                      value: state.quizzesCompletedCount == 0
                          ? '—'
                          : Formatters.progressPercent(
                              state.overallQuizAccuracy,
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),

          // Offline System & Cache Sync
          const SectionHeader(
            title: 'Offline System',
            padding: EdgeInsets.only(bottom: 10),
          ),
          framedCard(
            Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.offline_pin_rounded,
                    color: Color(0xFF15803D),
                  ),
                  title: const Text('Offline Library Ready'),
                  subtitle: Text(
                    '${state.allStories.length} stories · ${state.bundledIllustrationCount} illustrations · Search, bookmarks, quizzes & profile cached locally',
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: state.isSyncing
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.2),
                        )
                      : const Icon(
                          Icons.sync_rounded,
                          color: KadhoraColors.terracottaOchre,
                        ),
                  title: const Text('Sync & verify local cache'),
                  subtitle: Text(_formatSyncTime(state.lastSyncedAt)),
                  onTap: state.isSyncing ? null : () => _syncCache(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          // Preferred Language (8 Indian Languages)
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
          const SizedBox(height: 22),

          // Appearance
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
          const SizedBox(height: 22),

          // Reader Text Size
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
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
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

          // About & Account Actions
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
                  leading: Icon(
                    Icons.verified_outlined,
                    color: KadhoraColors.terracottaOchre,
                  ),
                  title: Text('Application ID'),
                  subtitle: Text(AppConstants.applicationId),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.translate_rounded,
                    color: KadhoraColors.terracottaOchre,
                  ),
                  title: const Text('Collection'),
                  subtitle: Text(
                    '${state.allStories.length} Indian folk stories · ${AppLanguage.supported.length} languages · v${AppConstants.version}',
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.restore_rounded,
                    color: KadhoraColors.templeCrimson,
                  ),
                  title: Text(
                    strings.settingsReset,
                    style: const TextStyle(
                      color: KadhoraColors.templeCrimson,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () => _confirmReset(context),
                ),
                if (user != null) ...[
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
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontSize: 17.5,
            color: isDark
                ? KadhoraColors.marigoldGold
                : KadhoraColors.templeCrimson,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelSmall,
        ),
      ],
    );
  }
}
