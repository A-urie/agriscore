import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/sync_provider.dart';

class SyncIndicator extends StatelessWidget {
  const SyncIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    final syncProv = context.watch<SyncProvider>();
    final icon = syncProv.hasPendingSync
        ? Icons.cloud_upload
        : Icons.cloud_done;

    return Stack(
      children: [
        IconButton(
          icon: Icon(icon, color: AppColors.blanc, size: 20),
          onPressed: () {
            if (syncProv.hasPendingSync) {
              syncProv.syncNow();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Synchronisation en cours...'),
                  duration: Duration(seconds: 2),
                ),
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Tout est à jour ✓'),
                  duration: Duration(seconds: 2),
                ),
              );
            }
          },
          tooltip: syncProv.hasPendingSync
              ? '${syncProv.pendingCount} élément(s) à synchroniser'
              : 'Tout est synchronisé',
        ),
        if (syncProv.hasPendingSync && syncProv.pendingCount > 0)
          Positioned(
            right: 2,
            top: 2,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(
                color: AppColors.or,
                shape: BoxShape.circle,
              ),
              child: Text(
                '${syncProv.pendingCount}',
                style: const TextStyle(
                  fontSize: 8,
                  fontWeight: FontWeight.bold,
                  color: AppColors.blanc,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class SyncBanner extends StatelessWidget {
  const SyncBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final syncProv = context.watch<SyncProvider>();

    if (!syncProv.hasPendingSync) return const SizedBox.shrink();

    return GestureDetector(
      onTap: () => context.read<SyncProvider>().syncNow(),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        color: AppColors.orange,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_upload, color: AppColors.blanc, size: 16),
            const SizedBox(width: 8),
            Text(
              '${syncProv.pendingCount} élément(s) en attente de synchronisation — Appuyez pour synchroniser',
              style: const TextStyle(
                color: AppColors.blanc,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
