import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/models/recolte_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/parcelle_provider.dart';
import '../../../providers/recolte_provider.dart';
import '../../widgets/offline_banner.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ParcelleProvider>().loadParcelles();
      context.read<RecolteProvider>().loadRecoltes();
    });
  }

  @override
  Widget build(BuildContext context) {
    final recoltes = context.watch<RecolteProvider>().recoltes;
    final parcelleProv = context.watch<ParcelleProvider>();

    String cultureFor(RecolteModel r) {
      final p = parcelleProv.parcelles.where((p) => p.id == r.parcelleId);
      return p.isNotEmpty ? p.first.typeCulture : 'Autre';
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistiques'),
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
                _ChartCard(
                  title: 'Récoltes par type de culture',
                  subtitle: 'Diagramme en barres',
                  height: 250,
                  child: _BarChartWidget(
                    recoltes: recoltes,
                    cultureFor: cultureFor,
                  ),
                ),
                const SizedBox(height: 16),
                _ChartCard(
                  title: 'Répartition des cultures',
                  subtitle: 'Diagramme circulaire',
                  height: 300,
                  child: _PieChartWidget(
                    recoltes: recoltes,
                    cultureFor: cultureFor,
                  ),
                ),
                const SizedBox(height: 16),
                _ChartCard(
                  title: 'Évolution des récoltes',
                  subtitle: 'Diagramme linéaire',
                  height: 250,
                  child: _LineChartWidget(recoltes: recoltes),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final double height;
  final Widget child;

  const _ChartCard({
    required this.title,
    required this.subtitle,
    required this.height,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(subtitle,
                style: TextStyle(
                    fontSize: 12, color: AppColors.textSecondary)),
            const SizedBox(height: 16),
            SizedBox(height: height, child: child),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// Bar Chart
// ============================================================
class _BarChartWidget extends StatelessWidget {
  final List<RecolteModel> recoltes;
  final String Function(RecolteModel) cultureFor;
  const _BarChartWidget({required this.recoltes, required this.cultureFor});

  @override
  Widget build(BuildContext context) {
    final grouped = <String, double>{};
    for (final r in recoltes) {
      final key = cultureFor(r);
      grouped.update(key, (v) => v + r.quantiteKg,
          ifAbsent: () => r.quantiteKg);
    }
    if (grouped.isEmpty) {
      return const Center(child: Text('Aucune donnée'));
    }
    final entries = grouped.entries.toList();
    final maxY = entries.fold<double>(0, (m, e) => e.value > m ? e.value : m);

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxY * 1.2,
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipItem: (group, _, rod, __) => BarTooltipItem(
                '${rod.toY.toStringAsFixed(0)} kg', const TextStyle(color: AppColors.blanc)),
          ),
        ),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (v, _) {
                final i = v.toInt();
                if (i < 0 || i >= entries.length) return const SizedBox();
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(entries[i].key,
                      style: const TextStyle(fontSize: 10)),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (v, _) =>
                  Text('${v.toInt()}', style: const TextStyle(fontSize: 10)),
            ),
          ),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        barGroups: entries.asMap().entries.map((e) => BarChartGroupData(
              x: e.key,
              barRods: [
                BarChartRodData(
                  toY: e.value.value,
                  color: AppColors.vertForet,
                  width: 24,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(6)),
                ),
              ],
            )).toList(),
      ),
    );
  }
}

// ============================================================
// Pie Chart
// ============================================================
class _PieChartWidget extends StatelessWidget {
  final List<RecolteModel> recoltes;
  final String Function(RecolteModel) cultureFor;
  const _PieChartWidget({required this.recoltes, required this.cultureFor});

  static const _colors = [
    AppColors.vertForet,
    AppColors.vertCroissance,
    AppColors.or,
    AppColors.orange,
    AppColors.rouge,
    Colors.blue,
    Colors.purple,
  ];

  @override
  Widget build(BuildContext context) {
    final grouped = <String, double>{};
    double total = 0;
    for (final r in recoltes) {
      final key = cultureFor(r);
      grouped.update(key, (v) => v + r.quantiteKg,
          ifAbsent: () => r.quantiteKg);
      total += r.quantiteKg;
    }
    if (grouped.isEmpty) {
      return const Center(child: Text('Aucune donnée'));
    }
    final entries = grouped.entries.toList();

    return Column(
      children: [
        Expanded(
          child: PieChart(
            PieChartData(
              sections: entries.asMap().entries.map((e) => PieChartSectionData(
                    value: e.value.value,
                    title: '${(e.value.value / total * 100).toInt()}%',
                    color: _colors[e.key % _colors.length],
                    radius: 50,
                    titleStyle: const TextStyle(
                        color: AppColors.blanc,
                        fontWeight: FontWeight.bold,
                        fontSize: 12),
                  )).toList(),
              centerSpaceRadius: 30,
              sectionsSpace: 2,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 4,
          children: entries.asMap().entries.map((e) => Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: _colors[e.key % _colors.length],
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(e.value.key, style: const TextStyle(fontSize: 12)),
                ],
              )).toList(),
        ),
      ],
    );
  }
}

// ============================================================
// Line Chart
// ============================================================
class _LineChartWidget extends StatelessWidget {
  final List<RecolteModel> recoltes;
  const _LineChartWidget({required this.recoltes});

  @override
  Widget build(BuildContext context) {
    final byMonth = <String, double>{};
    for (final r in recoltes) {
      final key = '${r.dateRecolte.month}/${r.dateRecolte.year}';
      byMonth.update(key, (v) => v + r.quantiteKg,
          ifAbsent: () => r.quantiteKg);
    }
    if (byMonth.isEmpty) {
      return const Center(child: Text('Aucune donnée'));
    }
    final entries = byMonth.entries.toList();
    final maxY = entries.fold<double>(0, (m, e) => e.value > m ? e.value : m);

    return LineChart(
      LineChartData(
        minY: 0,
        maxY: maxY * 1.2,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: maxY > 0 ? maxY / 4 : 1,
        ),
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (v, _) {
                final i = v.toInt();
                if (i < 0 || i >= entries.length) return const SizedBox();
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(entries[i].key,
                      style: const TextStyle(fontSize: 9)),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (v, _) =>
                  Text('${v.toInt()}', style: const TextStyle(fontSize: 10)),
            ),
          ),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: entries.asMap().entries.map((e) =>
                FlSpot(e.key.toDouble(), e.value.value)).toList(),
            isCurved: true,
            color: AppColors.vertForet,
            barWidth: 3,
            dotData: FlDotData(
              show: true,
              getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(
                  radius: 4,
                  color: AppColors.vertForet,
                  strokeWidth: 2,
                  strokeColor: AppColors.blanc),
            ),
            belowBarData: BarAreaData(
              show: true,
              color: AppColors.vertForet.withValues(alpha: 0.1),
            ),
          ),
        ],
      ),
    );
  }
}
