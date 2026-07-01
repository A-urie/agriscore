import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../providers/locale_provider.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<LocaleProvider>().strings;
    return Scaffold(
      appBar: AppBar(
        title: Text(s['home.notifications']!),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.notifications_none, size: 64, color: AppColors.vertForet),
            const SizedBox(height: 16),
            Text(
              s['no_data']!,
              style: const TextStyle(fontSize: 18, color: AppColors.vertForet),
            ),
            const SizedBox(height: 8),
            const Text(
              'Les notifications apparaîtront ici',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
