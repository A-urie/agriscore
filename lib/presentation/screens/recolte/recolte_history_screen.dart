import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/models/recolte_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/recolte_provider.dart';
import '../../../providers/locale_provider.dart';

class RecolteHistoryScreen extends StatefulWidget {
  const RecolteHistoryScreen({super.key});

  @override
  State<RecolteHistoryScreen> createState() => _RecolteHistoryScreenState();
}

class _RecolteHistoryScreenState extends State<RecolteHistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RecolteProvider>().loadRecoltes();
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<LocaleProvider>().strings;
    final auth = context.watch<AuthProvider>();
    final recolteProv = context.watch<RecolteProvider>();
    final userId = auth.currentUser?.id ?? '';
    final recoltes = recolteProv.getByAgriculteur(userId);
    final validees = recoltes.where((r) => r.estValidee).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(s['recolte.title']!),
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
      body: recolteProv.isLoading
          ? const Center(child: CircularProgressIndicator())
          : recoltes.isEmpty
              ? _emptyState()
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildGlobalStats(validees),
                      const SizedBox(height: 24),
                      if (validees.length >= 2) _buildTrendChart(validees),
                      const SizedBox(height: 24),
                      _buildCampaignList(recoltes),
                    ],
                  ),
                ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.grass, size: 64, color: AppColors.textSecondary),
          const SizedBox(height: 12),
          Text(
            'Aucune récolte enregistrée',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildGlobalStats(List<RecolteModel> validees) {
    final totalKg = validees.fold(0.0, (s, r) => s + r.quantiteKg);
    final totalFcfa = validees.fold(0.0, (s, r) => s + r.prixTotal);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.vertForet, AppColors.vertCroissance],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Text(
            'Bilan toutes campagnes',
            style: TextStyle(color: AppColors.blanc, fontSize: 14),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _StatItem(
                label: 'Récoltes',
                value: '${validees.length}',
                icon: Icons.grass,
              ),
              _StatItem(
                label: 'Total kg',
                value: totalKg.toStringAsFixed(0),
                icon: Icons.monitor_weight,
              ),
              _StatItem(
                label: 'Total FCFA',
                value: totalFcfa.toStringAsFixed(0),
                icon: Icons.monetization_on,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTrendChart(List<RecolteModel> validees) {
    final sorted = List<RecolteModel>.from(validees)
      ..sort((a, b) => a.dateRecolte.compareTo(b.dateRecolte));

    final spots = sorted.asMap().entries.map(
      (e) => FlSpot(e.key.toDouble(), e.value.quantiteKg),
    ).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Tendance des récoltes',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 200,
          child: LineChart(
            LineChartData(
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (value) => FlLine(
                  color: Colors.grey.shade200,
                  strokeWidth: 1,
                ),
              ),
              titlesData: FlTitlesData(
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 40,
                    getTitlesWidget: (value, _) => Text(
                      '${value.toInt()}',
                      style: const TextStyle(fontSize: 10),
                    ),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: 1,
                    getTitlesWidget: (value, _) {
                      final idx = value.toInt();
                      if (idx < 0 || idx >= sorted.length) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          '${sorted[idx].dateRecolte.day}/${sorted[idx].dateRecolte.month}',
                          style: const TextStyle(fontSize: 8),
                        ),
                      );
                    },
                  ),
                ),
                topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false)),
              ),
              borderData: FlBorderData(show: false),
              lineBarsData: [
                LineChartBarData(
                  spots: spots,
                  isCurved: true,
                  color: AppColors.vertForet,
                  barWidth: 3,
                  dotData: FlDotData(
                    show: true,
                    getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(
                      radius: 4,
                      color: AppColors.vertForet,
                      strokeWidth: 2,
                      strokeColor: AppColors.blanc,
                    ),
                  ),
                  belowBarData: BarAreaData(
                    show: true,
                    color: AppColors.vertForet.withValues(alpha: 0.1),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCampaignList(List<RecolteModel> recoltes) {
    final grouped = <int, List<RecolteModel>>{};
    for (final r in recoltes) {
      final year = r.dateRecolte.year;
      grouped.putIfAbsent(year, () => []).add(r);
    }
    final years = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Par campagne',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ...years.map(
          (year) => _CampaignCard(
            year: year,
            recoltes: grouped[year]!,
          ),
        ),
      ],
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatItem({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: AppColors.blanc, size: 24),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.blanc,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: const TextStyle(color: AppColors.blanc, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _CampaignCard extends StatelessWidget {
  final int year;
  final List<RecolteModel> recoltes;

  const _CampaignCard({required this.year, required this.recoltes});

  @override
  Widget build(BuildContext context) {
    final validees = recoltes.where((r) => r.estValidee).toList();
    final totalKg = validees.fold(0.0, (s, r) => s + r.quantiteKg);
    final totalFcfa = validees.fold(0.0, (s, r) => s + r.prixTotal);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ExpansionTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.vertForet.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '$year',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.vertForet,
            ),
          ),
        ),
        title: Text('Campagne $year',
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(
          '${recoltes.length} récolte(s) — ${totalKg.toStringAsFixed(0)} kg',
          style: const TextStyle(fontSize: 12),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              children: [
                _CampaignStat(
                    label: 'Total récoltes',
                    value: '${recoltes.length}'),
                _CampaignStat(
                    label: 'Validées',
                    value: '${validees.length}'),
                _CampaignStat(
                    label: 'Quantité totale',
                    value: '${totalKg.toStringAsFixed(0)} kg'),
                _CampaignStat(
                    label: 'Revenu total',
                    value: '${totalFcfa.toStringAsFixed(0)} FCFA'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CampaignStat extends StatelessWidget {
  final String label;
  final String value;

  const _CampaignStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: AppColors.textSecondary)),
          Text(value,
              style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
