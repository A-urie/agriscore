import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/parcelle_provider.dart';
import '../../../providers/recolte_provider.dart';
import '../../../providers/score_provider.dart';
import '../../../providers/locale_provider.dart';
import '../../../providers/chat_provider.dart';
import '../credits/credits_screen.dart';
import '../exploitation/exploitation_screen.dart';
import '../score/score_screen.dart';
import '../chat/chat_screen.dart';
import '../../widgets/offline_banner.dart';
import '../../widgets/sync_indicator.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;

  void _switchToTab(int index) {
    setState(() => _selectedIndex = index);
  }

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      _DashboardHome(onNavigateToTab: _switchToTab),
      const ExploitationScreen(),
      const CreditsScreen(),
      const ScoreScreen(),
      const ChatListScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final s = context.watch<LocaleProvider>().strings;
    final user = auth.currentUser;

    return Scaffold(
      appBar: _selectedIndex == 0
          ? AppBar(
              title: Text('${s['home.greeting']!}, ${user?.prenom ?? ''} 👋'),
              actions: [
                const SyncIndicator(),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.notifications_outlined),
                  onPressed: () => context.push('/notifications'),
                ),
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
                  icon: const Icon(Icons.logout),
                  onPressed: () {
                    auth.logout();
                    context.go('/login');
                  },
                ),
              ],
            )
          : null,
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (i) => setState(() => _selectedIndex = i),
        selectedItemColor: AppColors.vertForet,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Accueil',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.landscape),
            label: 'Parcelles',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.account_balance),
            label: 'Crédits',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: 'Mon Score',
          ),
          BottomNavigationBarItem(
            icon: context.watch<ChatProvider>().totalUnread > 0
                ? Badge(
                    isLabelVisible: true,
                    label: Text('${context.watch<ChatProvider>().totalUnread}'),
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

class _DashboardHome extends StatefulWidget {
  final void Function(int index) onNavigateToTab;

  const _DashboardHome({required this.onNavigateToTab});

  @override
  State<_DashboardHome> createState() => _DashboardHomeState();
}

class _DashboardHomeState extends State<_DashboardHome> {
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) {
      _loaded = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final auth = context.read<AuthProvider>();
        final userId = auth.currentUser?.id ?? '';
        final parcelleProv = context.read<ParcelleProvider>();
        final recolteProv = context.read<RecolteProvider>();
        final scoreProv = context.read<ScoreProvider>();
        await parcelleProv.loadParcelles();
        await recolteProv.loadRecoltes();
        if (!mounted) return;
        scoreProv.loadScore(userId,
            parcelles: parcelleProv.parcelles,
            recoltes: recolteProv.recoltes);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<LocaleProvider>().strings;
    final scoreProv = context.watch<ScoreProvider>();
    final score = scoreProv.score;

    return Column(
      children: [
        const SyncBanner(),
        const OfflineBanner(),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Card score
                GestureDetector(
                  onTap: () => widget.onNavigateToTab(3),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.vertForet, AppColors.vertCroissance],
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: scoreProv.isLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.blanc,
                            ),
                          )
                        : Column(
                            children: [
                              Text(
                                s['score.title']!,
                                style: const TextStyle(color: AppColors.blanc, fontSize: 14),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '${score?.valeur ?? 0}',
                                style: const TextStyle(
                                  color: AppColors.or,
                                  fontSize: 56,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const Text(
                                '/ 1000',
                                style: TextStyle(color: AppColors.blanc),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: score != null && score.valeur >= 700
                                      ? Colors.green.shade300
                                      : score != null && score.valeur >= 400
                                          ? Colors.orange.shade300
                                          : Colors.red.shade300,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  score?.niveauLabel ?? '...',
                                  style: const TextStyle(color: AppColors.blanc),
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 24),

                // Actions rapides
                const Text(
                  'Actions rapides',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.4,
                  children: [
                    _ActionCard(
                      icon: Icons.add_circle,
                      label: 'Saisir récolte',
                      color: AppColors.vertForet,
                      onTap: () => context.push('/add-recolte'),
                    ),
                    _ActionCard(
                      icon: Icons.landscape,
                      label: s['parcelle.title']!,
                      color: AppColors.vertCroissance,
                      onTap: () => widget.onNavigateToTab(1),
                    ),
                    _ActionCard(
                      icon: Icons.request_page,
                      label: 'Demander crédit',
                      color: AppColors.or,
                      onTap: () => context.push('/add-credit'),
                    ),
                    _ActionCard(
                      icon: Icons.bar_chart,
                      label: 'Voir mon score',
                      color: Colors.blueGrey,
                      onTap: () => widget.onNavigateToTab(3),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(color: color, fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
