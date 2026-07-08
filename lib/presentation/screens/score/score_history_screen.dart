import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/score_provider.dart';

class ScoreHistoryScreen extends StatefulWidget {
  const ScoreHistoryScreen({super.key});

  @override
  State<ScoreHistoryScreen> createState() => _ScoreHistoryScreenState();
}

class _ScoreHistoryScreenState extends State<ScoreHistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ScoreProvider>().loadHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    final scoreProv = context.watch<ScoreProvider>();
    final history = scoreProv.scoreHistory;
    final score = scoreProv.score;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Évolution du score'),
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
      body: history.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.timeline, size: 64, color: AppColors.textSecondary),
                  const SizedBox(height: 12),
                  Text('Aucun historique disponible',
                      style: TextStyle(color: AppColors.textSecondary)),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (score != null)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.vertForet, AppColors.vertCroissance],
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          const Text('Score actuel',
                              style: TextStyle(color: AppColors.blanc, fontSize: 14)),
                          const SizedBox(height: 8),
                          Text('${score.valeur}',
                              style: const TextStyle(
                                color: AppColors.or,
                                fontSize: 48,
                                fontWeight: FontWeight.bold,
                              )),
                          Text('/ 1000',
                              style: TextStyle(color: AppColors.blanc.withValues(alpha: 0.8))),
                        ],
                      ),
                    ),
                  const SizedBox(height: 24),
                  const Text('Historique',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  if (history.length >= 2)
                    SizedBox(
                      height: 200,
                      child: LineChart(
                        LineChartData(
                          gridData: FlGridData(
                            show: true,
                            drawVerticalLine: false,
                            getDrawingHorizontalLine: (value) =>
                                FlLine(color: Colors.grey.shade200, strokeWidth: 1),
                          ),
                          titlesData: FlTitlesData(
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 40,
                                getTitlesWidget: (value, _) =>
                                    Text('${value.toInt()}',
                                        style: const TextStyle(fontSize: 10)),
                              ),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                interval: 1,
                                getTitlesWidget: (value, _) {
                                  final idx = value.toInt();
                                  if (idx < 0 || idx >= history.length) {
                                    return const SizedBox.shrink();
                                  }
                                  final date = history[idx].dateCalcul;
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      '${date.day}/${date.month}',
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
                              spots: history.asMap().entries.map(
                                (e) => FlSpot(e.key.toDouble(), e.value.valeur.toDouble()),
                              ).toList(),
                              isCurved: true,
                              color: AppColors.vertForet,
                              barWidth: 3,
                              dotData: FlDotData(
                                show: true,
                                getDotPainter: (_, __, ___, ____) =>
                                    FlDotCirclePainter(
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
                  const SizedBox(height: 16),
                  ...history.reversed.map((s) => Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: s.valeur >= 700
                                  ? Colors.green.withValues(alpha: 0.1)
                                  : s.valeur >= 400
                                      ? AppColors.or.withValues(alpha: 0.1)
                                      : AppColors.rouge.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${s.valeur}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: s.valeur >= 700
                                    ? Colors.green
                                    : s.valeur >= 400
                                        ? AppColors.or
                                        : AppColors.rouge,
                              ),
                            ),
                          ),
                          title: Text(s.niveauLabel,
                              style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text(
                            '${s.dateCalcul.day}/${s.dateCalcul.month}/${s.dateCalcul.year}',
                            style: const TextStyle(fontSize: 12),
                          ),
                          trailing: Text(
                            '${s.facteurs.length} facteurs',
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                        ),
                      )),
                ],
              ),
            ),
    );
  }
}
