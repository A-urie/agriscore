import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/recolte_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/parcelle_provider.dart';
import '../../providers/recolte_provider.dart';
import '../../providers/score_provider.dart';

class ValidationCard extends StatelessWidget {
  final RecolteModel recolte;

  const ValidationCard({super.key, required this.recolte});

  @override
  Widget build(BuildContext context) {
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
                const Icon(Icons.grass, color: AppColors.vertForet),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${recolte.quantiteKg.toStringAsFixed(0)} kg',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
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
                  child: const Text(
                    'En attente',
                    style: TextStyle(
                        fontSize: 11,
                        color: AppColors.orange,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('${recolte.prixVente.toStringAsFixed(0)} FCFA/kg'),
            Text(
              'Total : ${recolte.prixTotal.toStringAsFixed(0)} FCFA',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            Text(
              '${recolte.dateRecolte.day}/${recolte.dateRecolte.month}/${recolte.dateRecolte.year}',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            if (recolte.notes != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'Note : ${recolte.notes}',
                  style: TextStyle(
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                      color: AppColors.textSecondary),
                ),
              ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () => _valider(context, RecolteStatut.validee, null),
                  icon: const Icon(Icons.check, size: 18),
                  label: const Text('Valider'),
                  style: TextButton.styleFrom(
                      foregroundColor: AppColors.vertForet),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: () => _rejeter(context),
                  icon: const Icon(Icons.close, size: 18),
                  label: const Text('Rejeter'),
                  style:
                      TextButton.styleFrom(foregroundColor: AppColors.rouge),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _valider(BuildContext context, RecolteStatut statut, String? motif) {
    final agent = context.read<AuthProvider>().currentUser;
    final recolteProv = context.read<RecolteProvider>();
    recolteProv.validerRecolte(
      recolte.id,
      agent?.id ?? '',
      statut: statut,
      motifRejet: motif,
    );

    final scoreProv = context.read<ScoreProvider>();
    final parcellesProv = context.read<ParcelleProvider>();
    if (agent != null) {
      scoreProv.recalculerScore(
        recolte.agriculteurId,
        parcelles: parcellesProv.parcelles,
        recoltes: recolteProv.recoltes,
      );
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          statut == RecolteStatut.validee
              ? 'Récolte validée'
              : 'Récolte rejetée',
        ),
        backgroundColor: statut == RecolteStatut.validee
            ? AppColors.vertForet
            : AppColors.rouge,
      ),
    );
  }

  void _rejeter(BuildContext context) {
    final motifController = TextEditingController();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Rejeter la récolte'),
        content: TextField(
          controller: motifController,
          decoration: const InputDecoration(
            labelText: 'Motif du rejet',
            hintText: 'Ex: quantité non conforme',
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () {
              motifController.dispose();
              Navigator.pop(dialogContext);
            },
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              final motif = motifController.text;
              motifController.dispose();
              Navigator.pop(dialogContext);
              _valider(context, RecolteStatut.rejetee, motif);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.rouge,
              foregroundColor: AppColors.blanc,
            ),
            child: const Text('Rejeter'),
          ),
        ],
      ),
    );
  }
}
