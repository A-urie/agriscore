import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/locale_provider.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  static final List<_NotificationItem> _demoNotifications = [
    _NotificationItem(
      icon: Icons.score,
      color: AppColors.vertForet,
      title: 'Score mis à jour',
      subtitle: 'Votre score AgriScore est maintenant de 580',
      time: 'Il y a 2 jours',
      isNew: true,
    ),
    _NotificationItem(
      icon: Icons.landscape,
      color: AppColors.vertCroissance,
      title: 'Parcelle validée',
      subtitle: 'Votre parcelle « Champ de maïs nord » a été validée par la coopérative',
      time: 'Il y a 5 jours',
      isNew: true,
    ),
    _NotificationItem(
      icon: Icons.request_page,
      color: AppColors.or,
      title: 'Demande de crédit',
      subtitle: 'Votre demande de 150 000 CFA est en cours d\'examen',
      time: 'Il y a 1 semaine',
      isNew: false,
    ),
    _NotificationItem(
      icon: Icons.check_circle,
      color: Colors.green,
      title: 'Récolte approuvée',
      subtitle: '3 200 kg de maïs ont été approuvés pour la saison 2025',
      time: 'Il y a 2 semaines',
      isNew: false,
    ),
    _NotificationItem(
      icon: Icons.sync,
      color: Colors.blue,
      title: 'Synchronisation terminée',
      subtitle: 'Toutes vos données sont à jour',
      time: 'Il y a 3 semaines',
      isNew: false,
    ),
    _NotificationItem(
      icon: Icons.warning_amber,
      color: AppColors.orange,
      title: 'Action requise',
      subtitle: 'Ajoutez une nouvelle récolte pour maintenir votre score à jour',
      time: 'Il y a 1 mois',
      isNew: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final s = context.watch<LocaleProvider>().strings;
    return Scaffold(
      appBar: AppBar(
        title: Text(s['home.notifications']!),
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
      body: _demoNotifications.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.notifications_none, size: 64, color: AppColors.vertForet),
                  SizedBox(height: 16),
                  Text(
                    'Aucune notification',
                    style: TextStyle(fontSize: 18, color: AppColors.vertForet),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Les notifications apparaîtront ici',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _demoNotifications.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final n = _demoNotifications[index];
                return _NotificationTile(notification: n);
              },
            ),
    );
  }
}

class _NotificationItem {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final String time;
  final bool isNew;

  const _NotificationItem({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.time,
    required this.isNew,
  });
}

class _NotificationTile extends StatelessWidget {
  final _NotificationItem notification;

  const _NotificationTile({required this.notification});

  @override
  Widget build(BuildContext context) {
    final n = notification;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      leading: CircleAvatar(
        backgroundColor: n.color.withValues(alpha: 0.15),
        child: Icon(n.icon, color: n.color, size: 22),
      ),
      title: Row(
        children: [
          Expanded(
            child: Text(
              n.title,
              style: TextStyle(
                fontWeight: n.isNew ? FontWeight.bold : FontWeight.normal,
                fontSize: 15,
              ),
            ),
          ),
          if (n.isNew)
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: AppColors.rouge,
                shape: BoxShape.circle,
              ),
            ),
        ],
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          Text(n.subtitle, style: const TextStyle(fontSize: 13)),
          const SizedBox(height: 4),
          Text(n.time, style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}
