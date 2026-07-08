import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/models/parcelle_model.dart';
import '../../../data/models/recolte_model.dart';
import '../../../data/services/local_storage_service.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/parcelle_provider.dart';
import '../../../providers/recolte_provider.dart';
import '../../../providers/locale_provider.dart';
import '../../../providers/chat_provider.dart';
import '../chat/chat_screen.dart';
import '../map/map_screen.dart';
import '../../widgets/offline_banner.dart';
import '../../widgets/validation_card.dart';

class AgentDashboardScreen extends StatefulWidget {
  const AgentDashboardScreen({super.key});

  @override
  State<AgentDashboardScreen> createState() => _AgentDashboardScreenState();
}

class _AgentDashboardScreenState extends State<AgentDashboardScreen> {
  int _navIndex = 0;
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ParcelleProvider>().loadParcelles();
      context.read<RecolteProvider>().loadRecoltes();
    });
  }

  void _selectFarmerAndAdd(BuildContext context) {
    final s = context.read<LocaleProvider>().strings;
    final farmers = LocalStorageService.getAgriculteurs();
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s['agent.add_farmer']!,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ...farmers.map(
              (f) => ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.vertForet.withValues(alpha: 0.1),
                  child: Text(
                    '${f.prenom[0]}${f.nom[0]}',
                    style: const TextStyle(color: AppColors.vertForet),
                  ),
                ),
                title: Text('${f.prenom} ${f.nom}'),
                subtitle: Text(f.telephone),
                trailing: PopupMenuButton<String>(
                  onSelected: (value) {
                    Navigator.pop(sheetContext);
                    if (value == 'parcelle') {
                      context.push('/add-parcelle', extra: {
                        'agriculteurId': f.id,
                      });
                    } else {
                      context.push('/add-recolte', extra: {
                        'agriculteurId': f.id,
                      });
                    }
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'parcelle',
                      child: ListTile(
                        leading: const Icon(Icons.landscape),
                        title: Text(s['agent.add_parcelle']!),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    PopupMenuItem(
                      value: 'recolte',
                      child: ListTile(
                        leading: const Icon(Icons.grass),
                        title: Text(s['agent.add_recolte']!),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(
    RecolteProvider recolteProv,
    ParcelleProvider parcelleProv,
    List<RecolteModel> recoltesEnAttente,
    List<ParcelleModel> parcellesEnAttente,
  ) {
    if (_navIndex == 1) return const MapScreen();
    if (_navIndex == 2) return const ChatListScreen();

    return Column(
      children: [
        const OfflineBanner(),
        // Statistiques rapides
        Container(
          padding: const EdgeInsets.all(16),
          color: AppColors.vertForet.withValues(alpha: 0.05),
          child: Row(
            children: [
              _StatBadge(
                icon: Icons.grass,
                label: 'Récoltes',
                count: recoltesEnAttente.length,
                color: AppColors.orange,
              ),
              const SizedBox(width: 12),
              _StatBadge(
                icon: Icons.landscape,
                label: 'Parcelles',
                count: parcellesEnAttente.length,
                color: AppColors.orange,
              ),
              const SizedBox(width: 12),
              _StatBadge(
                icon: Icons.check_circle,
                label: 'Validés',
                count: recolteProv.nombreRecoltesValidees,
                color: AppColors.vertForet,
              ),
            ],
          ),
        ),
        // Filtres
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              _FilterChip(
                label: 'Récoltes',
                selected: _selectedTab == 0,
                onTap: () => setState(() => _selectedTab = 0),
              ),
              const SizedBox(width: 8),
              _FilterChip(
                label: 'Parcelles',
                selected: _selectedTab == 1,
                onTap: () => setState(() => _selectedTab = 1),
              ),
            ],
          ),
        ),
        // Liste
        Expanded(
          child: _selectedTab == 0
              ? _RecoltesValidationList(
                  recoltes: recoltesEnAttente,
                )
              : _ParcellesValidationList(
                  parcelles: parcellesEnAttente,
                ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<LocaleProvider>().strings;
    final recolteProv = context.watch<RecolteProvider>();
    final parcelleProv = context.watch<ParcelleProvider>();

    final recoltesEnAttente =
        recolteProv.getByStatut(RecolteStatut.enAttente);
    final parcellesEnAttente =
        parcelleProv.parcelles.where((p) => !p.validee).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(s['agent.title']!),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            tooltip: s['profile.title']!,
            onPressed: () => context.push('/profile'),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: s['settings.title']!,
            onPressed: () => context.push('/settings'),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<RecolteProvider>().loadRecoltes();
              context.read<ParcelleProvider>().loadParcelles();
            },
          ),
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
      floatingActionButton: _navIndex == 0
          ? FloatingActionButton.extended(
              backgroundColor: AppColors.vertForet,
              icon: const Icon(Icons.person_add, color: AppColors.blanc),
              label: Text(s['agent.add_farmer']!,
                  style: const TextStyle(color: AppColors.blanc)),
              onPressed: () => _selectFarmerAndAdd(context),
            )
          : null,
      body: _buildBody(recolteProv, parcelleProv, recoltesEnAttente,
          parcellesEnAttente),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _navIndex,
        onTap: (i) => setState(() => _navIndex = i),
        selectedItemColor: AppColors.vertForet,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.verified),
            label: 'Validations',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.map),
            label: 'Carte',
          ),
          BottomNavigationBarItem(
            icon: context.watch<ChatProvider>().totalUnread > 0
                ? Badge(
                    isLabelVisible: true,
                    label:
                        Text('${context.watch<ChatProvider>().totalUnread}'),
                    child: const Icon(Icons.chat_bubble_outline),
                  )
                : const Icon(Icons.chat_bubble_outline),
            label: 'Chat',
          ),
        ],
      ),
    );
  }
}

class _StatBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final int count;
  final Color color;

  const _StatBadge({
    required this.icon,
    required this.label,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.blanc,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(
              '$count',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.vertForet : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.vertForet),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? AppColors.blanc : AppColors.vertForet,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _RecoltesValidationList extends StatelessWidget {
  final List<RecolteModel> recoltes;

  const _RecoltesValidationList({required this.recoltes});

  @override
  Widget build(BuildContext context) {
    if (recoltes.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle,
                size: 64, color: AppColors.vertForet),
            const SizedBox(height: 12),
            Text(
              'Toutes les récoltes sont validées',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: recoltes.length,
      itemBuilder: (_, i) => ValidationCard(recolte: recoltes[i]),
    );
  }
}

class _ParcellesValidationList extends StatelessWidget {
  final List<ParcelleModel> parcelles;

  const _ParcellesValidationList({required this.parcelles});

  @override
  Widget build(BuildContext context) {
    if (parcelles.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle,
                size: 64, color: AppColors.vertForet),
            const SizedBox(height: 12),
            Text(
              'Toutes les parcelles sont validées',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: parcelles.length,
      itemBuilder: (_, i) => _ParcelleValidationCard(parcelle: parcelles[i]),
    );
  }
}

class _ParcelleValidationCard extends StatelessWidget {
  final ParcelleModel parcelle;

  const _ParcelleValidationCard({required this.parcelle});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<LocaleProvider>().strings;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.landscape, color: AppColors.vertForet),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    parcelle.nom ?? parcelle.typeCulture,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.orange.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.orange),
                  ),
                  child: Text(
                    s['filter.pending']!,
                    style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.orange,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('${parcelle.typeCulture} — ${parcelle.superficieLabel}'),
            Text(
              '${parcelle.dateCreation.day}/${parcelle.dateCreation.month}/${parcelle.dateCreation.year}',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () => _validerParcelle(context, true),
                  icon: const Icon(Icons.check, size: 18),
                  label: Text(s['validate']!),
                  style: TextButton.styleFrom(foregroundColor: AppColors.vertForet),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: () => _validerParcelle(context, false),
                  icon: const Icon(Icons.close, size: 18),
                  label: Text(s['reject']!),
                  style: TextButton.styleFrom(foregroundColor: AppColors.rouge),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _validerParcelle(BuildContext context, bool validee) {
    context.read<ParcelleProvider>().updateParcelle(
          parcelle.copyWith(validee: validee),
        );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            validee ? 'Parcelle validée' : 'Parcelle rejetée'),
        backgroundColor:
            validee ? AppColors.vertForet : AppColors.rouge,
      ),
    );
  }
}
