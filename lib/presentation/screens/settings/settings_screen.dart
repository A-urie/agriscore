import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/locale_provider.dart';
import '../../../providers/theme_provider.dart';
import '../../../data/services/local_storage_service.dart';
import '../../widgets/offline_banner.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const _languages = [
    {'code': 'fr', 'label': 'Français', 'flag': '🇫🇷'},
    {'code': 'dioula', 'label': 'Dioula', 'flag': '🇨🇮'},
    {'code': 'baoule', 'label': 'Baoulé', 'flag': '🇨🇮'},
  ];

  void _confirmClearData(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.read<LocaleProvider>().strings['confirm']!),
        content: const Text(
          'Voulez-vous effacer toutes les données locales ? '
          'Cette action est irréversible.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              LocalStorageService.clear();
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Données effacées')),
              );
            },
            child: const Text('Effacer', style: TextStyle(color: AppColors.rouge)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleProvider>();
    final theme = context.watch<ThemeProvider>();
    final s = locale.strings;

    return Scaffold(
      appBar: AppBar(
        title: Text(s['settings.title']!),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Déconnexion',
            onPressed: () {
              context.read<AuthProvider>().logout();
              context.go('/login');
            },
          ),
        ],
      ),
      body: Column(
        children: [
          const OfflineBanner(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // --- Profil ---
                Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: AppColors.vertForet,
                      child: Icon(Icons.person, color: AppColors.blanc),
                    ),
                    title: Text(s['profile.title']!),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push('/profile'),
                  ),
                ),
                const SizedBox(height: 16),

                // --- Langue ---
                Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.language,
                                color: AppColors.vertForet),
                            const SizedBox(width: 12),
                            Text(s['settings.language']!,
                                style: const TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 16),
                        ..._languages.map((lang) => RadioListTile<String>(
                              value: lang['code']!,
                              groupValue: locale.locale,
                              title: Text('${lang['flag']}  ${lang['label']}'),
                              activeColor: AppColors.vertForet,
                              onChanged: (v) {
                            if (v != null) locale.setLocale(v);
                          },
                            )),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // --- Thème ---
                Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(theme.isDark ? Icons.dark_mode : Icons.light_mode,
                                color: AppColors.vertForet),
                            const SizedBox(width: 12),
                            Text(s['settings.theme']!,
                                style: const TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 16),
                        SwitchListTile(
                          title: Text(theme.isDark
                              ? s['settings.dark']!
                              : s['settings.light']!),
                          subtitle: const Text('Thème sombre / clair'),
                          value: theme.isDark,
                          activeColor: AppColors.vertForet,
                          onChanged: (_) => theme.toggle(),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // --- Carte & Statistiques ---
                Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.map, color: AppColors.vertForet),
                        title: const Text('Carte des parcelles'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push('/map'),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.bar_chart, color: AppColors.vertForet),
                        title: const Text('Statistiques & Diagrammes'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push('/analytics'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // --- Données ---
                Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  child: ListTile(
                    leading: const Icon(Icons.delete_sweep, color: AppColors.rouge),
                    title: const Text('Effacer les données locales'),
                    onTap: () => _confirmClearData(context),
                  ),
                ),
                const SizedBox(height: 16),

                // --- À propos ---
                Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  child: ListTile(
                    leading: const Icon(Icons.info_outline, color: AppColors.vertForet),
                    title: const Text('À propos'),
                    subtitle: const Text('AgriScore v1.0.0'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
