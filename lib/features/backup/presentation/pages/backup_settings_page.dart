import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:submersion/core/platform/device_capabilities.dart';
import 'package:submersion/features/backup/domain/entities/backup_settings.dart';
import 'package:submersion/features/backup/presentation/providers/backup_copy_providers.dart';
import 'package:submersion/features/backup/presentation/providers/backup_providers.dart';
import 'package:submersion/features/backup/presentation/providers/cross_device_retention_providers.dart';
import 'package:submersion/features/backup/presentation/providers/quarantined_database_providers.dart';
import 'package:submersion/features/backup/presentation/widgets/backup_actions.dart';
import 'package:submersion/features/backup/presentation/widgets/backup_auto_row.dart';
import 'package:submersion/features/backup/presentation/widgets/backup_copy_row.dart';
import 'package:submersion/features/backup/presentation/widgets/backup_download_tile.dart';
import 'package:submersion/features/backup/presentation/widgets/backup_encryption_section.dart';
import 'package:submersion/features/backup/presentation/widgets/backup_extra_copy_rows.dart';
import 'package:submersion/features/backup/presentation/widgets/backup_history_section.dart';
import 'package:submersion/features/backup/presentation/widgets/backup_operation_feedback.dart';
import 'package:submersion/features/backup/presentation/widgets/backup_status_line.dart';
import 'package:submersion/features/backup/presentation/widgets/backup_storage_section.dart';
import 'package:submersion/features/backup/presentation/widgets/quarantined_databases_section.dart';
import 'package:submersion/features/settings/presentation/providers/account_group_providers.dart';
import 'package:submersion/features/settings/presentation/providers/data_row_status_providers.dart';
import 'package:submersion/l10n/l10n_extension.dart';

/// Backups (spec section 8.2, reordered by issue #5412): what is true
/// first, then how backups run, where the copy goes, the two actions,
/// Storage, Password protection, any set-aside databases, and History last
/// so a long list never hides the settings above it. Restore completion
/// (RestoreCompletePage + restartApp) is handled app-wide in SubmersionApp,
/// so it fires even if this page is disposed mid-restore.
class BackupSettingsPage extends ConsumerWidget {
  const BackupSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // A browser has no backup folders or schedules: its page downloads the
    // database and restores one the picker reads (issue #4121).
    if (ref.watch(deviceCapabilitiesProvider).isBrowser) {
      return Scaffold(
        appBar: AppBar(title: Text(context.l10n.settings_backups_title)),
        body: BackupOperationSnackBars(
          child: ListView(
            children: const [
              SizedBox(height: 8),
              BackupDownloadTile(),
              RestoreFromFileTile(),
              SizedBox(height: 24),
            ],
          ),
        ),
      );
    }
    _holdSectionData(ref);
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.settings_backups_title)),
      // Results come as snack bars, so no line appears in the list and
      // pushes its rows down (issue #5463).
      body: BackupOperationSnackBars(
        child: ListView(
          children: const [
            SizedBox(height: 8),
            BackupStatusLine(),
            BackupAutoRow(),
            BackupCopyRow(),
            BackupExtraCopyRows(),
            BackupNowTile(),
            RestoreFromFileTile(),
            Divider(),
            BackupStorageSection(),
            Divider(),
            BackupEncryptionSection(),
            Divider(),
            // Renders nothing when a restore set nothing aside (issue #1923),
            // and draws its own divider below when it does.
            QuarantinedDatabasesSection(),
            BackupHistorySection(),
            SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  /// Keeps what the sections load for as long as the page is open. The list
  /// tears down a section scrolled out of view, and an auto-disposed result
  /// only that section watched goes with it: scrolling back up built the
  /// section short, then grew it, and the rows below jumped (issue #6194).
  /// Listened to rather than watched, so a result rebuilds only its section.
  void _holdSectionData(WidgetRef ref) {
    ref.listen(accountGroupsProvider, (_, _) {});
    ref.listen(backupCopyTargetProvider, (_, _) {});
    ref.listen(crossDeviceRetentionActiveProvider, (_, _) {});
    ref.listen(quarantinedDatabasesProvider, (_, _) {});
    ref.listen(backupHistoryProvider, (_, _) {});
    ref.listen(backupOriginResolverProvider, (_, _) {});
    // Read only for a backup that went to the cloud, as the status line does.
    final lastWentToCloud = ref.watch(
      backupSettingsProvider.select(
        (s) => s.lastBackupDestination == LastBackupDestination.cloud,
      ),
    );
    if (lastWentToCloud) {
      ref.listen(lastBackupCloudAccountLabelProvider, (_, _) {});
    }
  }
}
