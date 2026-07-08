import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/credit_provider.dart';
import '../../../providers/locale_provider.dart';
import '../../widgets/custom_button.dart';

class CreditsScreen extends StatefulWidget {
  const CreditsScreen({super.key});

  @override
  State<CreditsScreen> createState() => _CreditsScreenState();
}

class _CreditsScreenState extends State<CreditsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      if (auth.currentUser != null) {
        context.read<CreditProvider>().loadCredits(auth.currentUser!.id);
      }
    });
  }

  Color _statutColor(String statut) {
    switch (statut) {
      case 'approuve':
        return Colors.green;
      case 'rejete':
        return Colors.red;
      default:
        return AppColors.or;
    }
  }

  String _statutLabel(String statut) {
    switch (statut) {
      case 'approuve':
        return 'Approuvé';
      case 'rejete':
        return 'Rejeté';
      default:
        return 'En attente';
    }
  }

  IconData _statutIcon(String statut) {
    switch (statut) {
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
    final s = context.watch<LocaleProvider>().strings;
    final creditProv = context.watch<CreditProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(s['credit.title']!),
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
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.vertForet,
        icon: const Icon(Icons.add, color: AppColors.blanc),
        label: Text(
          s['credit.add']!,
          style: const TextStyle(color: AppColors.blanc),
        ),
        onPressed: () {
          final messenger = ScaffoldMessenger.of(context);
          context.push<bool>('/add-credit').then((result) {
            if (result == true) {
              messenger.showSnackBar(
                const SnackBar(
                  content: Text('Demande de crédit soumise avec succès'),
                  backgroundColor: AppColors.vertForet,
                ),
              );
            }
          });
        },
      ),
      body: creditProv.isLoading
          ? const Center(child: CircularProgressIndicator())
          : creditProv.credits.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.account_balance,
                          size: 64, color: Colors.grey.shade300),
                      const SizedBox(height: 12),
                      Text(
                        'Aucune demande de crédit',
                        style: TextStyle(color: Colors.grey.shade500),
                      ),
                      const SizedBox(height: 8),
                      CustomButton(
                        label: 'Faire une demande',
                        onPressed: () {
                          context.push('/add-credit');
                        },
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: creditProv.credits.length,
                  itemBuilder: (context, index) {
                    final c = creditProv.credits[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  c.montantFormate,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _statutColor(c.statut)
                                        .withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                        color: _statutColor(c.statut)),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        _statutIcon(c.statut),
                                        size: 14,
                                        color: _statutColor(c.statut),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        _statutLabel(c.statut),
                                        style: TextStyle(
                                          color: _statutColor(c.statut),
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                _InfoChip(
                                    icon: Icons.timeline,
                                    label: '${c.dureeMois} mois'),
                                const SizedBox(width: 12),
                                _InfoChip(
                                    icon: Icons.percent,
                                    label: '${c.tauxInteret}%'),
                                const SizedBox(width: 12),
                                _InfoChip(
                                    icon: Icons.score,
                                    label: 'Score: ${c.scoreAuMoment}'),
                              ],
                            ),
                            if (c.motif.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                'Motif: ${c.motif}',
                                style: const TextStyle(
                                    color: Colors.grey, fontSize: 12),
                              ),
                            ],
                            if (c.estRejete && c.motifRejet != null) ...[
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.red.withValues(alpha: 0.05),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.info_outline,
                                        color: Colors.red, size: 16),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        c.motifRejet!,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.red,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Colors.grey),
        const SizedBox(width: 4),
        Text(label,
            style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}
