import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/preferences.dart';
import '../../../app/session_page.dart';
import '../../../shared/localization.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/input_sheet.dart';
import '../../library/presentation/library_screens.dart';
import '../../playback/application/playback_session_controller.dart';
import '../../playback/presentation/sound_screens.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) =>
      SessionPage(title: context.l10n.settings, child: const SettingsView());
}

class SettingsView extends ConsumerWidget {
  const SettingsView({super.key});
  Widget _group(BuildContext context, String title, List<Widget> children) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 24, bottom: 10, left: 8),
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                children: [
                  for (var i = 0; i < children.length; i++) ...[
                    if (i > 0)
                      const Divider(height: 1, indent: 56, endIndent: 16),
                    children[i],
                  ],
                ],
              ),
            ),
          ),
        ],
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final preferences = ref.watch(preferencesProvider);
    final continueAfterAlbum = ref.watch(
      playbackProvider.select((s) => s.continueAfterAlbum),
    );
    return ReadingList(
      maxWidth: 640,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 20,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l.sessionStorageNotice,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        _group(context, l.general, [
          ListTile(
            leading: const Icon(Icons.language_rounded),
            title: Text(l.language),
            subtitle: Text(switch (preferences.language) {
              'es' => 'Español',
              'en' => 'English',
              _ => l.systemLanguage,
            }),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () async {
              final language = await chooseOption(context, l.language, [
                (
                  value: 'system',
                  label: l.systemLanguage,
                  icon: Icons.phone_android_rounded,
                ),
                (value: 'es', label: 'Español', icon: Icons.language_rounded),
                (value: 'en', label: 'English', icon: Icons.language_rounded),
              ]);
              if (!context.mounted || language == null) return;
              ref.read(preferencesProvider.notifier).language(language);
            },
          ),
          ListTile(
            leading: const Icon(Icons.palette_outlined),
            title: Text(l.appearance),
            subtitle: Text(switch (preferences.theme) {
              ThemeMode.system => l.systemTheme,
              ThemeMode.light => l.lightTheme,
              ThemeMode.dark => l.darkTheme,
            }),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () async {
              final theme = await chooseOption(context, l.appearance, [
                (
                  value: ThemeMode.system,
                  label: l.systemTheme,
                  icon: Icons.brightness_auto_rounded,
                ),
                (
                  value: ThemeMode.light,
                  label: l.lightTheme,
                  icon: Icons.light_mode_outlined,
                ),
                (
                  value: ThemeMode.dark,
                  label: l.darkTheme,
                  icon: Icons.dark_mode_outlined,
                ),
              ]);
              if (!context.mounted || theme == null) return;
              ref.read(preferencesProvider.notifier).theme(theme);
            },
          ),
          ListTile(
            leading: const Icon(Icons.graphic_eq_rounded),
            title: Text(l.equalizer),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => openScreen(context, const EqualizerScreen()),
          ),
        ]),
        _group(context, l.playbackSettings, [
          SwitchListTile(
            key: const ValueKey('continue-after-album'),
            secondary: const Icon(Icons.playlist_play_rounded),
            title: Text(l.continuePlayback),
            subtitle: Text(l.continuePlaybackDescription),
            value: continueAfterAlbum,
            onChanged: ref
                .read(playbackProvider.notifier)
                .setContinueAfterAlbum,
          ),
        ]),
        _group(context, l.library, [
          ListTile(
            leading: const Icon(Icons.library_add_outlined),
            title: Text(l.importMusic),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => openScreen(context, const ImportScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.folder_outlined),
            title: Text(l.permissionInfo),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => showDialog<void>(
              context: context,
              builder: (context) => AlertDialog(
                scrollable: true,
                title: Text(l.permissionInfo),
                content: Text(l.permissionInfoBody),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(l.close),
                  ),
                ],
              ),
            ),
          ),
        ]),
        _group(context, l.about, [
          ListTile(
            leading: const Icon(Icons.system_update_outlined),
            title: Text(l.updates),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => openScreen(context, const UpdatesScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline_rounded),
            title: Text(l.about),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => openScreen(context, const AboutScreen()),
          ),
        ]),
      ],
    );
  }
}

class UpdatesScreen extends StatelessWidget {
  const UpdatesScreen({super.key});
  @override
  Widget build(BuildContext context) => SessionPage(
    title: context.l10n.updates,
    child: ReadingList(children: [Text(context.l10n.updatesNotConfigured)]),
  );
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SessionPage(
      title: l.about,
      child: ReadingList(
        maxWidth: 640,
        children: [
          const SizedBox(height: 20),
          Icon(
            Icons.graphic_eq_rounded,
            size: 80,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SectionTitle('MusicXFlow'),
          Text(l.aboutDescription),
          const SizedBox(height: 12),
          Text(l.usesLibmpv),
          const SizedBox(height: 12),
          Text(l.installedVersion),
          const SizedBox(height: 16),
          const Text('Copyright (C) 2026 Tony Villegas Hurtado'),
          const SizedBox(height: 12),
          Text(l.noWarranty),
          const SizedBox(height: 20),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: Text(l.license),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => openScreen(
              context,
              LegalTextScreen(title: l.license, asset: 'LICENSE'),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.code_rounded),
            title: Text(l.sourceCode),
            onTap: () => showDialog<void>(
              context: context,
              builder: (context) => AlertDialog(
                scrollable: true,
                title: Text(l.sourceCode),
                content: Text(l.sourcePending),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(l.close),
                  ),
                ],
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.balance_outlined),
            title: Text(l.licenses),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => openScreen(context, const LicensesScreen()),
          ),
        ],
      ),
    );
  }
}

class LicensesScreen extends StatelessWidget {
  const LicensesScreen({super.key});
  @override
  Widget build(BuildContext context) =>
      LicensePage(applicationName: context.l10n.appTitle);
}

class LegalTextScreen extends StatefulWidget {
  const LegalTextScreen({super.key, required this.title, required this.asset});
  final String title, asset;
  @override
  State<LegalTextScreen> createState() => _LegalTextScreenState();
}

class _LegalTextScreenState extends State<LegalTextScreen> {
  late final Future<String> _text = rootBundle.loadString(widget.asset);
  @override
  Widget build(BuildContext context) => SessionPage(
    title: widget.title,
    showMiniPlayer: false,
    child: FutureBuilder<String>(
      future: _text,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return ReadingList(children: [Text(context.l10n.legalLoadError)]);
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        return ReadingList(children: [SelectableText(snapshot.data!)]);
      },
    ),
  );
}
