import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/online_status_provider.dart';
import '../../core/theme/app_theme.dart';

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final online = context.watch<OnlineStatusProvider>();

    if (online.isOnline) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: AppColors.rouge,
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.wifi_off, color: AppColors.blanc, size: 16),
          SizedBox(width: 8),
          Text(
            'Mode hors-ligne — Les données seront synchronisées plus tard',
            style: TextStyle(color: AppColors.blanc, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
