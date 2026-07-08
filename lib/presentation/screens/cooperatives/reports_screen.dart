import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/models/report_model.dart';
import '../../../data/services/local_storage_service.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  List<ReportModel> _reports = [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _load();
  }

  void _load() {
    setState(() => _reports = LocalStorageService.getReports());
  }

  @override
  Widget build(BuildContext context) {
    if (_reports.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.inbox, size: 64, color: AppColors.textSecondary),
            const SizedBox(height: 16),
            Text('Boîte de réception vide',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 16)),
            const SizedBox(height: 8),
            Text(
              'Exportez un rapport depuis l\'onglet Dashboard',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _reports.length,
      itemBuilder: (_, i) {
        final r = _reports[i];
        final icon = switch (r.format) {
          'excel' => Icons.table_chart,
          'pdf' => Icons.picture_as_pdf,
          _ => Icons.text_snippet,
        };
        final color = switch (r.format) {
          'excel' => AppColors.vertForet,
          'pdf' => AppColors.rouge,
          _ => AppColors.orange,
        };

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: color.withValues(alpha: 0.1),
              child: Icon(icon, color: color),
            ),
            title: Text(r.title, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(
              '${r.format.toUpperCase()} — ${_formatDate(r.date)}',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            trailing: PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'delete') {
                  LocalStorageService.deleteReport(r.id);
                  _load();
                }
              },
              itemBuilder: (_) => [
                const PopupMenuItem(
                    value: 'delete',
                    child: Text('Supprimer', style: TextStyle(color: AppColors.rouge))),
              ],
            ),
            onTap: () => _viewReport(context, r),
          ),
        );
      },
    );
  }

  void _viewReport(BuildContext context, ReportModel r) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(r.title),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Format : ${r.format.toUpperCase()}',
                  style: TextStyle(color: AppColors.textSecondary)),
              const SizedBox(height: 4),
              Text('Date : ${_formatDate(r.date)}',
                  style: TextStyle(color: AppColors.textSecondary)),
              const SizedBox(height: 16),
              Text(r.content, style: const TextStyle(fontSize: 13)),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Fermer')),
        ],
      ),
    );
  }

  String _formatDate(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}
