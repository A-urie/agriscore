import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/models/credit_model.dart';
import '../../../data/services/local_storage_service.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/credit_provider.dart';
import '../../../providers/parcelle_provider.dart';
import '../../widgets/offline_banner.dart';

class CreditValidationScreen extends StatefulWidget {
  const CreditValidationScreen({super.key});

  @override
  State<CreditValidationScreen> createState() => _CreditValidationScreenState();
}

class _CreditValidationScreenState extends State<CreditValidationScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CreditProvider>().loadAllCredits();
      context.read<ParcelleProvider>().loadParcelles();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _approuver(CreditModel credit) {
    context.read<CreditProvider>().updateStatut(credit.id, 'approuve');
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Crédit approuvé ✓'),
        backgroundColor: AppColors.vertForet,
      ),
    );
  }

  void _showParcelles(CreditModel credit) {
    final allUsers = LocalStorageService.getAllUsers();
    final farmer = allUsers.where((u) => u.id == credit.agriculteurId).firstOrNull;
    final parcelles = context.read<ParcelleProvider>().getParcellesByAgriculteur(credit.agriculteurId);

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Parcelles de ${farmer?.prenom ?? credit.agriculteurId} ${farmer?.nom ?? ''}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            if (parcelles.isEmpty)
              const Text('Aucune parcelle',
                  style: TextStyle(color: AppColors.textSecondary))
            else
              ...parcelles.map((p) => ListTile(
                    leading: const Icon(Icons.terrain, color: AppColors.vertForet),
                    title: Text(p.typeCulture),
                    subtitle: Text('${p.superficie} ha - ${p.validee ? "Validée" : "En attente"}'),
                    onTap: () => Navigator.pop(ctx),
                  )),
          ],
        ),
      ),
    );
  }

  void _rejeter(CreditModel credit) {
    final motifCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Motif du rejet'),
        content: TextField(
          controller: motifCtrl,
          decoration: const InputDecoration(
            hintText: 'Raison du rejet...',
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              context.read<CreditProvider>().updateStatut(
                    credit.id,
                    'rejete',
                    motifRejet: motifCtrl.text.trim().isEmpty
                        ? null
                        : motifCtrl.text.trim(),
                  );
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Crédit rejeté ✗'),
                  backgroundColor: AppColors.rouge,
                ),
              );
            },
            child: const Text('Rejeter',
                style: TextStyle(color: AppColors.rouge)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final creditProv = context.watch<CreditProvider>();
    final enAttente = creditProv.enAttente;
    final approuves = creditProv.approuves;
    final rejetes = creditProv.rejetes;

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text('Validation des crédits'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            tooltip: 'Mon profil',
            onPressed: () => context.push('/profile'),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Paramètres',
            onPressed: () => context.push('/settings'),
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
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.blanc,
          labelColor: AppColors.blanc,
          unselectedLabelColor: AppColors.blanc.withValues(alpha: 0.6),
          tabs: [
            Tab(text: 'En attente (${enAttente.length})'),
            Tab(text: 'Approuvés (${approuves.length})'),
            Tab(text: 'Rejetés (${rejetes.length})'),
          ],
        ),
      ),
      body: Column(
        children: [
          const OfflineBanner(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildList(context, enAttente, showActions: true),
                _buildList(context, approuves),
                _buildList(context, rejetes),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList(BuildContext context, List<CreditModel> credits,
      {bool showActions = false}) {
    if (credits.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.account_balance,
                size: 64, color: AppColors.textSecondary),
            const SizedBox(height: 12),
            const Text('Aucun crédit',
                style: TextStyle(color: AppColors.textSecondary)),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: credits.length,
      itemBuilder: (_, i) => _CreditValidationCard(
        credit: credits[i],
        showActions: showActions,
        onApprouver: showActions ? () => _approuver(credits[i]) : null,
        onRejeter: showActions ? () => _rejeter(credits[i]) : null,
        onVoirParcelles: () => _showParcelles(credits[i]),
      ),
    );
  }
}

class _CreditValidationCard extends StatelessWidget {
  final CreditModel credit;
  final bool showActions;
  final VoidCallback? onApprouver;
  final VoidCallback? onRejeter;
  final VoidCallback? onVoirParcelles;

  const _CreditValidationCard({
    required this.credit,
    required this.showActions,
    this.onApprouver,
    this.onRejeter,
    this.onVoirParcelles,
  });

  Color _couleurStatut() {
    switch (credit.statut) {
      case 'approuve':
        return AppColors.vertForet;
      case 'rejete':
        return AppColors.rouge;
      default:
        return AppColors.or;
    }
  }

  String _labelStatut() {
    switch (credit.statut) {
      case 'approuve':
        return 'Approuvé';
      case 'rejete':
        return 'Rejeté';
      default:
        return 'En attente';
    }
  }

  IconData _iconStatut() {
    switch (credit.statut) {
      case 'approuve':
        return Icons.check_circle;
      case 'rejete':
        return Icons.cancel;
      default:
        return Icons.hourglass_empty;
    }
  }

  @override
  Widget build(BuildContext context) {
    final allUsers = LocalStorageService.getAllUsers();
    final farmer = allUsers.where((u) => u.id == credit.agriculteurId).firstOrNull;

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
                CircleAvatar(
                  backgroundColor: AppColors.vertForet.withValues(alpha: 0.1),
                  child: const Icon(Icons.person, color: AppColors.vertForet),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        farmer != null
                            ? '${farmer.prenom} ${farmer.nom}'
                            : credit.agriculteurId,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        credit.id.length > 8 ? credit.id.substring(0, 8) : credit.id,
                        style: const TextStyle(
                            fontSize: 11, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _couleurStatut().withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _couleurStatut()),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(_iconStatut(), size: 14, color: _couleurStatut()),
                      const SizedBox(width: 4),
                      Text(_labelStatut(),
                          style: TextStyle(
                              fontSize: 12, color: _couleurStatut())),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _MiniStat(label: 'Montant', value: credit.montantFormate),
                const SizedBox(width: 16),
                _MiniStat(label: 'Durée', value: '${credit.dureeMois} mois'),
                const SizedBox(width: 16),
                _MiniStat(label: 'Taux', value: '${credit.tauxInteret}%'),
                const SizedBox(width: 16),
                _MiniStat(label: 'Score', value: '${credit.scoreAuMoment}'),
              ],
            ),
            if (credit.motif.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('Motif: ${credit.motif}',
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textSecondary)),
            ],
            if (!showActions) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: onVoirParcelles,
                  icon: const Icon(Icons.terrain, size: 16),
                  label: const Text('Voir parcelles'),
                  style: TextButton.styleFrom(foregroundColor: AppColors.vertForet),
                ),
              ),
            ],
            if (credit.motifRejet != null) ...[
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.rouge.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline,
                        color: AppColors.rouge, size: 16),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(credit.motifRejet!,
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.rouge)),
                    ),
                  ],
                ),
              ),
            ],
            if (showActions) ...[
              const Divider(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  OutlinedButton.icon(
                    onPressed: onVoirParcelles,
                    icon: const Icon(Icons.terrain, size: 18),
                    label: const Text('Parcelles'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.vertForet,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextButton.icon(
                        onPressed: onRejeter,
                        icon: const Icon(Icons.close, size: 18),
                        label: const Text('Rejeter'),
                        style: TextButton.styleFrom(foregroundColor: AppColors.rouge),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        onPressed: onApprouver,
                        icon: const Icon(Icons.check, size: 18),
                        label: const Text('Approuver'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.vertForet,
                          foregroundColor: AppColors.blanc,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;

  const _MiniStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value,
            style: const TextStyle(
                fontWeight: FontWeight.bold, fontSize: 14)),
        Text(label,
            style: const TextStyle(
                fontSize: 11, color: AppColors.textSecondary)),
      ],
    );
  }
}
