import 'dart:io';

import 'package:excel/excel.dart' hide Border;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/models/parcelle_model.dart';
import '../../../data/models/recolte_model.dart';
import '../../../data/models/report_model.dart';
import '../../../data/models/user_model.dart';
import '../../../data/services/local_storage_service.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/parcelle_provider.dart';
import '../../../providers/recolte_provider.dart';
import '../../../providers/score_provider.dart';
import '../../../providers/chat_provider.dart';
import '../../widgets/offline_banner.dart';
import '../../widgets/validation_card.dart';
import '../chat/chat_screen.dart';
import 'reports_screen.dart';

class CooperativeDashboardScreen extends StatefulWidget {
  const CooperativeDashboardScreen({super.key});

  @override
  State<CooperativeDashboardScreen> createState() =>
      _CooperativeDashboardScreenState();
}

class _CooperativeDashboardScreenState
    extends State<CooperativeDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _navIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ParcelleProvider>().loadParcelles();
      context.read<RecolteProvider>().loadRecoltes();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String _buildReportContent(
    List<UserModel> agriculteurs,
    List<ParcelleModel> parcelles,
    List<RecolteModel> recoltes,
  ) {
    final buf = StringBuffer();
    buf.writeln('=== RAPPORT AGRISCORE ===');
    buf.writeln('Date: ${DateTime.now().toIso8601String().split('T')[0]}');
    buf.writeln('');

    for (final a in agriculteurs) {
      buf.writeln('--- ${a.prenom} ${a.nom} ---');
      buf.writeln('Téléphone: ${a.telephone}');
      final p = parcelles.where((p) => p.agriculteurId == a.id);
      buf.writeln('Parcelles: ${p.length}');
      for (final parc in p) {
        buf.writeln('  - ${parc.typeCulture} (${parc.superficieLabel})');
      }
      final r = recoltes.where((r) => r.agriculteurId == a.id);
      final total = r.fold<double>(0, (sum, r) => sum + r.quantiteKg);
      buf.writeln('Récoltes: ${r.length} (Total: ${total.toStringAsFixed(0)} kg)');
      buf.writeln('');
    }

    final totalKg = recoltes.fold<double>(0, (s, r) => s + r.quantiteKg);
    buf.writeln('=== RÉSUMÉ ===');
    buf.writeln('Total agriculteurs: ${agriculteurs.length}');
    buf.writeln('Total parcelles: ${parcelles.length}');
    buf.writeln('Total récoltes: ${recoltes.length}');
    buf.writeln('Total quantité: ${totalKg.toStringAsFixed(0)} kg');
    return buf.toString();
  }

  Future<void> _exportReport() async {
    final format = await showDialog<_ExportFormat>(
      context: context,
      builder: (ctx) => const _ExportFormatDialog(),
    );
    if (format == null || !mounted) return;

    final parcelles = context.read<ParcelleProvider>().parcelles;
    final recoltes = context.read<RecolteProvider>().recoltes;
    final agriculteurs = LocalStorageService.getAgriculteurs();

    if (agriculteurs.isEmpty) {
      _showError('Aucun agriculteur à exporter');
      return;
    }

    try {
      final content = _buildReportContent(agriculteurs, parcelles, recoltes);
      final formatLabel = format.name;
      await LocalStorageService.saveReport(ReportModel(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: 'Rapport AgriScore - ${DateTime.now().toIso8601String().split('T')[0]}',
        format: formatLabel,
        content: content,
        date: DateTime.now(),
      ));

      switch (format) {
        case _ExportFormat.text:
          await _exportText(agriculteurs, parcelles, recoltes);
        case _ExportFormat.excel:
          await _exportExcel(agriculteurs, parcelles, recoltes);
        case _ExportFormat.pdf:
          await _exportPdf(agriculteurs, parcelles, recoltes);
      }
      if (mounted) {
        setState(() => _navIndex = 2);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Rapport envoyé dans la boîte de réception'),
            backgroundColor: AppColors.vertForet,
          ),
        );
      }
    } catch (e) {
      _showError("Erreur lors de l'export : $e");
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.rouge),
    );
  }

  Future<void> _exportText(
    List<UserModel> agriculteurs,
    List<ParcelleModel> parcelles,
    List<RecolteModel> recoltes,
  ) async {
    final content = _buildReportContent(agriculteurs, parcelles, recoltes);
    await SharePlus.instance.share(
      ShareParams(text: content, subject: 'Rapport AgriScore'),
    );
  }

  Future<void> _exportExcel(
    List<UserModel> agriculteurs,
    List<ParcelleModel> parcelles,
    List<RecolteModel> recoltes,
  ) async {
    final excel = Excel.createExcel();
    final sheet = excel['Rapport'];

    sheet.cell(CellIndex.indexByString('A1')).value =
        TextCellValue('RAPPORT AGRISCORE');
    sheet.cell(CellIndex.indexByString('B1')).value =
        TextCellValue(DateTime.now().toIso8601String().split('T')[0]);
    sheet.merge(CellIndex.indexByString('A1'), CellIndex.indexByString('B1'));

    int row = 3;
    // Header
    sheet.cell(CellIndex.indexByString('A$row')).value =
        TextCellValue('Agriculteur');
    sheet.cell(CellIndex.indexByString('B$row')).value =
        TextCellValue('Téléphone');
    sheet.cell(CellIndex.indexByString('C$row')).value =
        TextCellValue('Parcelles');
    sheet.cell(CellIndex.indexByString('D$row')).value =
        TextCellValue('Récoltes');
    sheet.cell(CellIndex.indexByString('E$row')).value =
        TextCellValue('Total (kg)');
    sheet.cell(CellIndex.indexByString('F$row')).value =
        TextCellValue('Montant total (CFA)');
    row++;

    for (final a in agriculteurs) {
      final p = parcelles.where((p) => p.agriculteurId == a.id);
      final r = recoltes.where((r) => r.agriculteurId == a.id);
      final totalKg = r.fold<double>(0, (s, r) => s + r.quantiteKg);
      final totalCfa = r.fold<double>(0, (s, r) => s + r.prixTotal);

      sheet.cell(CellIndex.indexByString('A$row'))
          .value = TextCellValue('${a.prenom} ${a.nom}');
      sheet.cell(CellIndex.indexByString('B$row'))
          .value = TextCellValue(a.telephone);
      sheet.cell(CellIndex.indexByString('C$row'))
          .value = IntCellValue(p.length);
      sheet.cell(CellIndex.indexByString('D$row'))
          .value = IntCellValue(r.length);
      sheet.cell(CellIndex.indexByString('E$row'))
          .value = DoubleCellValue(totalKg);
      sheet.cell(CellIndex.indexByString('F$row'))
          .value = IntCellValue(totalCfa.toInt());
      row++;
    }

    // Summary
    row++;
    final totalParcelles = parcelles.length;
    final totalRecoltes = recoltes.length;
    final totalKg = recoltes.fold<double>(0, (s, r) => s + r.quantiteKg);
    final totalCfa = recoltes.fold<double>(0, (s, r) => s + r.prixTotal);

    sheet.cell(CellIndex.indexByString('A$row')).value =
        TextCellValue('RÉSUMÉ');
    sheet.cell(CellIndex.indexByString('B$row'))
        .value = TextCellValue('Total');
    row++;
    sheet.cell(CellIndex.indexByString('A$row'))
        .value = TextCellValue('Agriculteurs');
    sheet.cell(CellIndex.indexByString('B$row'))
        .value = IntCellValue(agriculteurs.length);
    row++;
    sheet.cell(CellIndex.indexByString('A$row'))
        .value = TextCellValue('Parcelles');
    sheet.cell(CellIndex.indexByString('B$row'))
        .value = IntCellValue(totalParcelles);
    row++;
    sheet.cell(CellIndex.indexByString('A$row'))
        .value = TextCellValue('Récoltes');
    sheet.cell(CellIndex.indexByString('B$row'))
        .value = IntCellValue(totalRecoltes);
    row++;
    sheet.cell(CellIndex.indexByString('A$row'))
        .value = TextCellValue('Total kg');
    sheet.cell(CellIndex.indexByString('B$row'))
        .value = DoubleCellValue(totalKg);
    row++;
    sheet.cell(CellIndex.indexByString('A$row'))
        .value = TextCellValue('Total CFA');
    sheet.cell(CellIndex.indexByString('B$row'))
        .value = IntCellValue(totalCfa.toInt());

    final bytes = excel.encode();
    if (bytes == null) return;

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/rapport_agriscore.xlsx');
    await file.writeAsBytes(bytes);

    final now = DateTime.now();
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        subject: 'Rapport AgriScore ${now.year}',
      ),
    );
  }

  Future<void> _exportPdf(
    List<UserModel> agriculteurs,
    List<ParcelleModel> parcelles,
    List<RecolteModel> recoltes,
  ) async {
    final doc = pw.Document();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (ctx) => [
          pw.Text('Rapport AgriScore',
              style: pw.TextStyle(
                  fontSize: 22,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.green800)),
          pw.SizedBox(height: 8),
          pw.Text(
              'Généré le ${DateTime.now().toIso8601String().split('T')[0]}'),
          pw.SizedBox(height: 16),
          for (final a in agriculteurs) ...[
            pw.Text('${a.prenom} ${a.nom}',
                style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 4),
            pw.Text('Téléphone: ${a.telephone}'),
            pw.SizedBox(height: 8),
            pw.TableHelper.fromTextArray(
              headers: ['Type', 'Superficie', 'Statut'],
              data: parcelles
                  .where((p) => p.agriculteurId == a.id)
                  .map((p) => [
                        p.typeCulture,
                        p.superficieLabel,
                        p.validee ? 'Validée' : 'En attente',
                      ])
                  .toList(),
              headerStyle: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.white),
              headerDecoration: const pw.BoxDecoration(
                  color: PdfColors.green700),
              cellStyle: const pw.TextStyle(fontSize: 10),
              border: const pw.TableBorder(
                top: pw.BorderSide(color: PdfColors.grey300),
                bottom: pw.BorderSide(color: PdfColors.grey300),
                left: pw.BorderSide(color: PdfColors.grey300),
                right: pw.BorderSide(color: PdfColors.grey300),
                horizontalInside: pw.BorderSide(color: PdfColors.grey300),
                verticalInside: pw.BorderSide(color: PdfColors.grey300),
              ),
            ),
            pw.SizedBox(height: 8),
            pw.TableHelper.fromTextArray(
              headers: [
                'Date',
                'Quantité (kg)',
                'Prix/kg',
                'Total (CFA)',
                'Statut'
              ],
              data: recoltes
                  .where((r) => r.agriculteurId == a.id)
                  .map((r) => [
                        '${r.dateRecolte.day.toString().padLeft(2, '0')}/${r.dateRecolte.month.toString().padLeft(2, '0')}/${r.dateRecolte.year}',
                        r.quantiteKg.toStringAsFixed(0),
                        r.prixVente.toStringAsFixed(0),
                        r.prixTotal.toStringAsFixed(0),
                        r.statutLabel,
                      ])
                  .toList(),
              headerStyle: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.white),
              headerDecoration: const pw.BoxDecoration(
                  color: PdfColors.blueGrey700),
              cellStyle: const pw.TextStyle(fontSize: 10),
              border: const pw.TableBorder(
                top: pw.BorderSide(color: PdfColors.grey300),
                bottom: pw.BorderSide(color: PdfColors.grey300),
                left: pw.BorderSide(color: PdfColors.grey300),
                right: pw.BorderSide(color: PdfColors.grey300),
                horizontalInside: pw.BorderSide(color: PdfColors.grey300),
                verticalInside: pw.BorderSide(color: PdfColors.grey300),
              ),
            ),
            pw.SizedBox(height: 16),
            pw.Divider(),
          ],
          pw.Text('Résumé',
              style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold)),
          pw.TableHelper.fromTextArray(
            headers: ['Indicateur', 'Valeur'],
            data: [
              ['Agriculteurs', agriculteurs.length.toString()],
              ['Parcelles', parcelles.length.toString()],
              ['Récoltes', recoltes.length.toString()],
              [
                'Total kg',
                recoltes
                    .fold<double>(0, (s, r) => s + r.quantiteKg)
                    .toStringAsFixed(0)
              ],
              [
                'Total CFA',
                recoltes
                    .fold<double>(0, (s, r) => s + r.prixTotal)
                    .toStringAsFixed(0)
              ],
            ],
            headerStyle: pw.TextStyle(
                fontWeight: pw.FontWeight.bold, color: PdfColors.white),
            headerDecoration:
                const pw.BoxDecoration(color: PdfColors.green800),
            cellStyle: const pw.TextStyle(fontSize: 10),
            border: const pw.TableBorder(
              top: pw.BorderSide(color: PdfColors.grey300),
              bottom: pw.BorderSide(color: PdfColors.grey300),
              left: pw.BorderSide(color: PdfColors.grey300),
              right: pw.BorderSide(color: PdfColors.grey300),
              horizontalInside: pw.BorderSide(color: PdfColors.grey300),
              verticalInside: pw.BorderSide(color: PdfColors.grey300),
            ),
          ),
        ],
      ),
    );

    final pdfBytes = await doc.save();
    await Printing.sharePdf(
      bytes: pdfBytes,
      filename: 'rapport_agriscore.pdf',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _navIndex == 0
          ? AppBar(
              title: const Text('Coopérative'),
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
                  icon: const Icon(Icons.share),
                  tooltip: 'Exporter le rapport',
                  onPressed: _exportReport,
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
                tabs: const [
                  Tab(icon: Icon(Icons.dashboard), text: 'Vue d\'ensemble'),
                  Tab(icon: Icon(Icons.people), text: 'Membres'),
                  Tab(icon: Icon(Icons.verified), text: 'Validations'),
                ],
              ),
            )
          : _navIndex == 1
              ? AppBar(
                  title: const Text('Chat'),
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
                  ],
                )
              : AppBar(
                  title: const Text('Boîte de réception'),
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
                  ],
                ),
      body: _navIndex == 0
          ? Column(
              children: [
                const OfflineBanner(),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _OverviewTab(),
                      _MembersTab(),
                      _ValidationTab(),
                    ],
                  ),
                ),
              ],
            )
          : _navIndex == 1
              ? const ChatListScreen()
              : const ReportsScreen(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _navIndex,
        onTap: (i) => setState(() => _navIndex = i),
        selectedItemColor: AppColors.vertForet,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.inbox),
            label: 'Rapports',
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

enum _ExportFormat { text, excel, pdf }

class _ExportFormatDialog extends StatelessWidget {
  const _ExportFormatDialog();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Exporter le rapport'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.text_fields, color: AppColors.vertForet),
            title: const Text('Texte'),
            subtitle: const Text('Rapport en texte brut'),
            onTap: () => Navigator.pop(context, _ExportFormat.text),
          ),
          ListTile(
            leading: const Icon(Icons.table_chart, color: AppColors.vertForet),
            title: const Text('Excel'),
            subtitle: const Text('Tableau au format .xlsx'),
            onTap: () => Navigator.pop(context, _ExportFormat.excel),
          ),
          ListTile(
            leading: const Icon(Icons.picture_as_pdf, color: AppColors.rouge),
            title: const Text('PDF'),
            subtitle: const Text('Rapport formaté en .pdf'),
            onTap: () => Navigator.pop(context, _ExportFormat.pdf),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
      ],
    );
  }
}

// ============================================================
// TAB 1: Vue d'ensemble
// ============================================================
class _OverviewTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final recoltes = context.watch<RecolteProvider>().recoltes;
    final parcelles = context.watch<ParcelleProvider>().parcelles;
    final agriculteurs = LocalStorageService.getAgriculteurs();
    final scores = context.watch<ScoreProvider>();

    // Stats clés
    final totalAgriculteurs = agriculteurs.length;
    final totalParcelles = parcelles.length;
    final totalRecoltes = recoltes.length;
    final totalKg = recoltes.fold<double>(0, (s, r) => s + r.quantiteKg);
    final validees = recoltes.where((r) => r.estValidee).length;

    // Scores (simulés ou depuis history)
    final scoreValues = agriculteurs.map((a) {
      final h = scores.scoreHistory.where((s) => s.agriculteurId == a.id);
      return h.isNotEmpty ? h.last.valeur : 0;
    }).toList();
    final avgScore = scoreValues.isEmpty
        ? 0.0
        : scoreValues.reduce((a, b) => a + b) / scoreValues.length;
    final hauts = scoreValues.where((v) => v >= 700).length;
    final bas = scoreValues.where((v) => v < 400).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Cartes stats
          Row(
            children: [
              _StatCard(
                icon: Icons.people,
                label: 'Producteurs',
                value: '$totalAgriculteurs',
                color: AppColors.vertForet,
              ),
              const SizedBox(width: 8),
              _StatCard(
                icon: Icons.landscape,
                label: 'Parcelles',
                value: '$totalParcelles',
                color: AppColors.vertCroissance,
              ),
              const SizedBox(width: 8),
              _StatCard(
                icon: Icons.grass,
                label: 'Récoltes',
                value: '$totalRecoltes',
                color: AppColors.or,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _StatCard(
                icon: Icons.check_circle,
                label: 'Validées',
                value: '$validees',
                color: AppColors.vertForet,
              ),
              const SizedBox(width: 8),
              _StatCard(
                icon: Icons.monitor_weight,
                label: 'Total kg',
                value: totalKg.toStringAsFixed(0),
                color: AppColors.orange,
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Score moyen
          Card(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text('Score moyen',
                      style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(
                    avgScore > 0 ? avgScore.toStringAsFixed(0) : 'N/A',
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: AppColors.vertForet,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _RiskBadge('Faible', hauts, AppColors.vertForet),
                      _RiskBadge('Moyen', scoreValues.length - hauts - bas, AppColors.or),
                      _RiskBadge('Élevé', bas, AppColors.rouge),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Mini bar chart des scores par agriculteur
          if (scoreValues.isNotEmpty && agriculteurs.isNotEmpty) ...[
            const Text('Scores par agriculteur',
                style: TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: 1000,
                  barTouchData: BarTouchData(
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipItem: (group, _, rod, __) => BarTooltipItem(
                          '${rod.toY.toInt()}',
                          const TextStyle(color: AppColors.blanc)),
                    ),
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (v, _) {
                          final i = v.toInt();
                          if (i < 0 || i >= agriculteurs.length) {
                            return const SizedBox();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              agriculteurs[i].prenom,
                              style: const TextStyle(fontSize: 9),
                            ),
                          );
                        },
                      ),
                    ),
                    leftTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: scoreValues
                      .asMap()
                      .entries
                      .map((e) => BarChartGroupData(
                            x: e.key,
                            barRods: [
                              BarChartRodData(
                                toY: e.value.toDouble(),
                                color: e.value >= 700
                                    ? AppColors.vertForet
                                    : e.value >= 400
                                        ? AppColors.or
                                        : AppColors.rouge,
                                width: 20,
                                borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(4)),
                              ),
                            ],
                          ))
                      .toList(),
                ),
              ),
            ),
          ],
          const SizedBox(height: 24),
          Card(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: ListTile(
              leading: const Icon(Icons.account_balance, color: AppColors.vertForet),
              title: const Text('Validation des crédits',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: const Text('Approuver ou rejeter les demandes'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/credit-validation'),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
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
            Text(value,
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: color)),
            Text(label,
                style:
                    TextStyle(fontSize: 11, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}

class _RiskBadge extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _RiskBadge(this.label, this.count, this.color);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text('$count',
            style:
                TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
      ],
    );
  }
}

// ============================================================
// TAB 2: Membres
// ============================================================
class _MembersTab extends StatefulWidget {
  @override
  State<_MembersTab> createState() => _MembersTabState();
}

class _MembersTabState extends State<_MembersTab> {
  List<UserModel> get agriculteurs => LocalStorageService.getAgriculteurs();

  void _refresh() => setState(() {});

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.vertForet,
        child: const Icon(Icons.person_add, color: AppColors.blanc),
        onPressed: () async {
          await context.push('/add-member');
          _refresh();
        },
      ),
      body: agriculteurs.isEmpty
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.people, size: 64, color: AppColors.textSecondary),
                  SizedBox(height: 12),
                  Text('Aucun membre',
                      style: TextStyle(color: AppColors.textSecondary)),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: agriculteurs.length,
              itemBuilder: (_, i) => _MemberCard(
                agriculteur: agriculteurs[i],
                onChanged: _refresh,
              ),
            ),
    );
  }
}

class _MemberCard extends StatelessWidget {
  final UserModel agriculteur;
  final VoidCallback onChanged;
  const _MemberCard({required this.agriculteur, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.vertForet.withValues(alpha: 0.1),
          child: Text(
            '${agriculteur.prenom[0]}${agriculteur.nom[0]}',
            style: const TextStyle(color: AppColors.vertForet),
          ),
        ),
        title: Text('${agriculteur.prenom} ${agriculteur.nom}'),
        subtitle: Text(agriculteur.telephone),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, size: 18),
              onPressed: () async {
                await context.push('/edit-member', extra: agriculteur);
                onChanged();
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete, size: 18, color: AppColors.rouge),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Supprimer'),
                    content: Text(
                        'Supprimer ${agriculteur.prenom} ${agriculteur.nom} ?'),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('Annuler')),
                      TextButton(
                        onPressed: () {
                          LocalStorageService.deleteUser(agriculteur.id);
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Membre supprimé'),
                              backgroundColor: AppColors.rouge,
                            ),
                          );
                          onChanged();
                        },
                        child: const Text('Supprimer',
                            style: TextStyle(color: AppColors.rouge)),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// TAB 3: Validations
// ============================================================
class _ValidationTab extends StatefulWidget {
  @override
  State<_ValidationTab> createState() => _ValidationTabState();
}

class _ValidationTabState extends State<_ValidationTab> {
  int _filterIndex = 0;

  @override
  Widget build(BuildContext context) {
    final recolteProv = context.watch<RecolteProvider>();
    final parcelleProv = context.watch<ParcelleProvider>();

    final recoltesEnAttente =
        recolteProv.getByStatut(RecolteStatut.enAttente);
    final parcellesEnAttente =
        parcelleProv.parcelles.where((p) => !p.validee).toList();

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              _FilterChip(
                label: 'Récoltes (${recoltesEnAttente.length})',
                selected: _filterIndex == 0,
                onTap: () => setState(() => _filterIndex = 0),
              ),
              const SizedBox(width: 8),
              _FilterChip(
                label: 'Parcelles (${parcellesEnAttente.length})',
                selected: _filterIndex == 1,
                onTap: () => setState(() => _filterIndex = 1),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (_filterIndex == 0) ...[
                if (recoltesEnAttente.isNotEmpty) ...[
                  const Text('Récoltes à valider',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  ...recoltesEnAttente
                      .map((r) => ValidationCard(recolte: r)),
                ],
              ],
              if (_filterIndex == 1) ...[
                if (parcellesEnAttente.isNotEmpty) ...[
                  const Text('Parcelles à valider',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  ...parcellesEnAttente.map((p) => Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: const Icon(Icons.landscape,
                              color: AppColors.vertForet),
                          title: Text(p.typeCulture),
                          subtitle: Text(p.superficieLabel),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.check,
                                    color: AppColors.vertForet),
                                onPressed: () => _validerParcelle(
                                    context, p, true),
                              ),
                              IconButton(
                                icon: const Icon(Icons.close,
                                    color: AppColors.rouge),
                                onPressed: () => _validerParcelle(
                                    context, p, false),
                              ),
                            ],
                          ),
                        ),
                      )),
                ],
              ],
              if ((_filterIndex == 0 && recoltesEnAttente.isEmpty) ||
                  (_filterIndex == 1 && parcellesEnAttente.isEmpty))
                const Center(
                  child: Column(
                    children: [
                      SizedBox(height: 48),
                      Icon(Icons.check_circle,
                          size: 64, color: AppColors.vertForet),
                      SizedBox(height: 12),
                      Text('Tout est validé'),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  void _validerParcelle(BuildContext context, ParcelleModel p, bool validee) {
    context.read<ParcelleProvider>().updateParcelle(p.copyWith(validee: validee));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(validee ? 'Parcelle validée' : 'Parcelle rejetée'),
        backgroundColor: validee ? AppColors.vertForet : AppColors.rouge,
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    this.onTap,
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
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}
