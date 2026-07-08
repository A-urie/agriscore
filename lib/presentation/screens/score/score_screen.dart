import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/models/score_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/parcelle_provider.dart';
import '../../../providers/recolte_provider.dart';
import '../../../providers/score_provider.dart';
import '../../../providers/locale_provider.dart';

class ScoreScreen extends StatefulWidget {
  const ScoreScreen({super.key});

  @override
  State<ScoreScreen> createState() => _ScoreScreenState();
}

class _ScoreScreenState extends State<ScoreScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final parcelleProv = context.read<ParcelleProvider>();
      final recolteProv = context.read<RecolteProvider>();
      final auth = context.read<AuthProvider>();
      final scoreProv = context.read<ScoreProvider>();
      await parcelleProv.loadParcelles();
      await recolteProv.loadRecoltes();
      if (!mounted) return;
      final userId = auth.currentUser?.id ?? '';
      scoreProv.loadScore(userId,
          parcelles: parcelleProv.parcelles,
          recoltes: recolteProv.recoltes);
      scoreProv.loadHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<LocaleProvider>().strings;
    final scoreProv = context.watch<ScoreProvider>();
    final score = scoreProv.score;

    return Scaffold(
      appBar: AppBar(
        title: Text(s['score.title']!),
        actions: [
          IconButton(
            icon: const Icon(Icons.timeline),
            tooltip: s['score.history']!,
            onPressed: () => context.push('/score-history'),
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
      body: scoreProv.isLoading || score == null
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildScoreJauge(score),
                  const SizedBox(height: 16),
                  _buildStatsRow(score),
                  const SizedBox(height: 16),
                  _buildNiveauBadge(score),
                  const SizedBox(height: 24),
                  _buildFacteursSection(score),
                  const SizedBox(height: 16),
                  _buildDetailsSection(score),
                  const SizedBox(height: 16),
                  _buildRecommandations(score),
                ],
              ),
            ),
    );
  }

  Widget _buildScoreJauge(ScoreModel score) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.vertForet, AppColors.vertCroissance],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Text(
            'Score de crédit',
            style: TextStyle(color: AppColors.blanc, fontSize: 16),
          ),
          const SizedBox(height: 12),
          Text(
            '${score.valeur}',
            style: const TextStyle(
              color: AppColors.or,
              fontSize: 72,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Text(
            '/ 1000',
            style: TextStyle(color: AppColors.blanc, fontSize: 18),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: score.valeur / 1000,
              backgroundColor: Colors.white30,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.or),
              minHeight: 12,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Dernier calcul : ${score.dateCalcul.day}/${score.dateCalcul.month}/${score.dateCalcul.year}',
            style: const TextStyle(color: AppColors.blanc, fontSize: 10),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(ScoreModel score) {
    final recoltValidees =
        int.tryParse(score.details?['recoltes_validees'] ?? '0') ?? 0;
    final recoltRejetees =
        int.tryParse(score.details?['recoltes_rejetees'] ?? '0') ?? 0;
    final superficie =
        double.tryParse(score.details?['superficie_ha'] ?? '0') ?? 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.blanc,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.vertForet.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _MiniStat(
              icon: Icons.landscape,
              label: 'Surface',
              value: '${superficie.toStringAsFixed(1)} ha',
              color: AppColors.vertForet,
            ),
          ),
          _MiniStatDivider(),
          Expanded(
            child: _MiniStat(
              icon: Icons.check_circle,
              label: 'Validées',
              value: '$recoltValidees',
              color: Colors.green,
            ),
          ),
          _MiniStatDivider(),
          Expanded(
            child: _MiniStat(
              icon: Icons.cancel,
              label: 'Rejetées',
              value: '$recoltRejetees',
              color: recoltRejetees > 0 ? AppColors.rouge : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNiveauBadge(ScoreModel score) {
    final couleur = score.valeur >= 700
        ? Colors.green
        : score.valeur >= 400
            ? AppColors.or
            : AppColors.rouge;
    final icone = score.valeur >= 700
        ? Icons.verified
        : score.valeur >= 400
            ? Icons.warning_amber
            : Icons.gpp_bad;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: couleur.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: couleur.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icone, color: couleur, size: 24),
          const SizedBox(width: 8),
          Text(
            'Risque ${score.niveauLabel}',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: couleur,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFacteursSection(ScoreModel score) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Facteurs clés',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ...score.facteurs.entries.map((e) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(e.key),
                      Text(
                        '${(e.value * 100).toInt()}%',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.vertForet,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: e.value,
                      backgroundColor: Colors.grey.shade200,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        e.value >= 0.7
                            ? Colors.green
                            : e.value >= 0.4
                                ? AppColors.or
                                : AppColors.rouge,
                      ),
                      minHeight: 8,
                    ),
                  ),
                ],
              ),
            )),
      ],
    );
  }

  Widget _buildDetailsSection(ScoreModel score) {
    final details = score.details;
    if (details == null || details.isEmpty) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.blanc,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Détails de calcul',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          _DetailRow(
            label: 'Superficie totale',
            value: '${details['superficie_ha']} ha',
          ),
          _DetailRow(
            label: 'Types de cultures',
            value: details['cultures'] ?? '0',
          ),
          _DetailRow(
            label: 'Récoltes totales',
            value: details['recoltes_total'] ?? '0',
          ),
          _DetailRow(
            label: 'Récoltes validées',
            value: details['recoltes_validees'] ?? '0',
          ),
          _DetailRow(
            label: 'Récoltes rejetées',
            value: details['recoltes_rejetees'] ?? '0',
          ),
          _DetailRow(
            label: 'Production totale',
            value: '${details['total_kg']} kg',
          ),
          _DetailRow(
            label: 'Revenu total',
            value: '${details['total_revenu']} FCFA',
          ),
          _DetailRow(
            label: 'Prix moyen/kg',
            value: '${details['prix_moyen_kg']} FCFA',
          ),
          _DetailRow(
            label: 'Ancienneté',
            value: '${details['anciennete_mois']} mois',
          ),
        ],
      ),
    );
  }

  Widget _buildRecommandations(ScoreModel score) {
    final suggestions = <String>[];
    final surface =
        double.tryParse(score.details?['superficie_ha'] ?? '0') ?? 0;
    final cultures =
        int.tryParse(score.details?['cultures'] ?? '0') ?? 0;
    final rejetees =
        int.tryParse(score.details?['recoltes_rejetees'] ?? '0') ?? 0;

    if (surface < 2) {
      suggestions.add('Augmenter votre surface cultivée pour améliorer le score.');
    }
    if (cultures < 3) {
      suggestions.add(
          'Diversifier vos cultures (cacao, manioc, etc.) pour réduire les risques.');
    }
    if (rejetees > 0) {
      suggestions.add(
          'Améliorer la qualité des récoltes pour réduire le taux de rejet.');
    }

    if (suggestions.isEmpty) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.orange.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.orange.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.lightbulb_outline, color: AppColors.or, size: 20),
              SizedBox(width: 8),
              Text(
                'Recommandations',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.or,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...suggestions.map((s) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('  •  ', style: TextStyle(color: AppColors.or)),
                    Expanded(child: Text(s, style: const TextStyle(fontSize: 13))),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _MiniStat({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: Colors.grey),
        ),
      ],
    );
  }
}

class _MiniStatDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      width: 1,
      color: Colors.grey.shade300,
      margin: const EdgeInsets.symmetric(horizontal: 4),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade600)),
          Text(value,
              style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
