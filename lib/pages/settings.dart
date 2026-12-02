import 'package:async_redux/async_redux.dart';
import 'package:easy_dynamic_theme/easy_dynamic_theme.dart';
import 'package:flutter/material.dart';

import '../../util/utils_functions.dart';
import '../redux/actions.dart';
import '../redux/app_state.dart';
import '../util/app_constants.dart';
import '../util/theme_extension.dart';
import '../util/widgets/app_parameter_value.dart';
import '../util/widgets/dialog_backup.dart';
import '../util/widgets/dialog_select_theme.dart';
import '../util/widgets/section_segmented_widget_list.dart';
import '../util/widgets/settings_switch.dart';
import 'changelog.dart';
import 'sync_page.dart';

class Settings extends StatefulWidget {
  @override
  State<Settings> createState() => SettingsState();

  const Settings({super.key});
}

class SettingsState extends State<Settings> {
  @override
  Widget build(BuildContext context) {
    final isSyncing = context.select((AppState state) => state.isSyncingShows);

    return Scaffold(
      appBar: AppBar(title: const Text("Settings")),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 75),
        children: <Widget>[
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: context.colors.primaryContainer,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 24.0, horizontal: 16.0),
              child: Column(
                children: [
                  Text(
                    AppConstants.appName,
                    style: context.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600, color: context.colors.onPrimaryContainer),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Version ${AppConstants.appVersion}',
                    style: context.textTheme.bodyMedium?.copyWith(color: context.colors.onPrimaryContainer.withValues(alpha: 0.8)),
                  ),
                ],
              ),
            ),
          ),
          SectionSegmentedWidgetList(
            title: "General",
            children: [
              ListTile(
                onTap: () => showDialog(
                  context: context,
                  builder: (BuildContext context) {
                    return const DialogSelectTheme();
                  },
                ),
                leading: const Icon(Icons.brightness_6_outlined),
                title: const Text("App theme"),
                subtitle: Text(UtilsFunctions.getThemeStringFormatted(EasyDynamicTheme.of(context).themeMode)),
              ),
              const SettingsSwitch(
                title: "Blurred background",
                parameterKey: AppConstants.showBlurredBackgroundOnDetailsAppParameter,
                subtitle: 'Show blurred poster background on details page',
                defaultValue: true,
              ),
            ],
          ),
          const SectionSegmentedWidgetList(
            title: "Home",
            children: [
              SettingsSwitch(
                title: "Show next episode info",
                subtitle: "Show next episode name on card",
                parameterKey: AppConstants.showNextEpisodeInfoAppParameter,
                defaultValue: true,
              ),
              SettingsSwitch(
                title: "Show remaining episodes",
                subtitle: "Show remaining episodes count on card",
                parameterKey: AppConstants.showRemainingEpisodesAppParameter,
                defaultValue: true,
              ),
              SettingsSwitch(
                title: "Show series status",
                subtitle: "Show series status (e.g. Returning Series) on card",
                parameterKey: AppConstants.showSeriesStatusAppParameter,
                defaultValue: false,
              ),
            ],
          ),
          SectionSegmentedWidgetList(
            title: "Data",
            children: [
              ListTile(
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const SyncPage()));
                },
                leading: const Icon(Icons.sync),
                title: const Text("Synchronization"),
              ),
            ],
          ),
          SectionSegmentedWidgetList(
            title: "Backup",
            children: [
              ListTile(
                onTap: isSyncing
                    ? null
                    : () async {
                        bool? result = await showDialog<bool>(
                          context: context,
                          builder: (BuildContext context) {
                            return const DialogBackup(isCreateBackup: true);
                          },
                        );

                        if (result == true && context.mounted) {
                          context.dispatch(LoadAppParametersAction());
                        }
                      },
                leading: const Icon(Icons.save_outlined),
                title: const Text("Backup now"),
                enabled: !isSyncing,
                subtitle: Row(
                  children: [
                    const Text("Last backup: "),
                    AppParameterValue(parameterKey: AppConstants.lastBackupDateAppParameter),
                  ],
                ),
              ),
              ListTile(
                onTap: isSyncing
                    ? null
                    : () async {
                        bool? result = await showDialog<bool>(
                          context: context,
                          builder: (BuildContext context) {
                            return const DialogBackup(isCreateBackup: false);
                          },
                        );

                        if (result == true && context.mounted) {
                          context.dispatch(LoadAppParametersAction());
                          context.dispatch(LoadTvShowsAction());
                          context.dispatch(LoadWatchedEpisodesAction());
                        }
                      },
                leading: const Icon(Icons.settings_backup_restore_outlined),
                title: const Text("Restore from backup"),
                enabled: !isSyncing,
              ),
            ],
          ),
          SectionSegmentedWidgetList(
            title: "About",
            children: [
              ListTile(
                leading: const Icon(Icons.article_outlined),
                title: const Text("Changelog"),
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (BuildContext context) => const Changelog()));
                },
              ),
            ],
          ),
          SectionSegmentedWidgetList(
            title: "Source Code",
            children: [
              ListTile(
                onTap: () {
                  UtilsFunctions.openGithubRepository();
                },
                leading: const Icon(Icons.open_in_new_outlined),
                title: const Text("View on GitHub"),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
