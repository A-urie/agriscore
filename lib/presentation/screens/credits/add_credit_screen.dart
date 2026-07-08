import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/models/credit_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/credit_provider.dart';
import '../../../providers/score_provider.dart';
import '../../../providers/locale_provider.dart';
import '../../widgets/custom_text_field.dart';

class AddCreditScreen extends StatefulWidget {
  const AddCreditScreen({super.key});

  @override
  State<AddCreditScreen> createState() => _AddCreditScreenState();
}

class _AddCreditScreenState extends State<AddCreditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _montantCtrl = TextEditingController();
  final _autreMotifCtrl = TextEditingController();
  int _dureeMois = 12;
  String _motif = CreditModel.motifs.first;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      final userId = auth.currentUser?.id ?? '';
      context.read<ScoreProvider>().loadScore(userId);
    });
  }

  @override
  void dispose() {
    _montantCtrl.dispose();
    _autreMotifCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final auth = context.read<AuthProvider>();
    final creditProv = context.read<CreditProvider>();
    final scoreProv = context.read<ScoreProvider>();

    if (auth.currentUser == null) return;
    final montant = double.tryParse(_montantCtrl.text.trim().replaceAll(',', ''));
    if (montant == null || montant <= 0) return;

    final motif = _motif == 'Autre' ? _autreMotifCtrl.text : _motif;

    await creditProv.addCredit(CreditModel(
      id: 'c${DateTime.now().millisecondsSinceEpoch}',
      agriculteurId: auth.currentUser!.id,
      montant: montant,
      dureeMois: _dureeMois,
      motif: motif,
      statut: 'en_attente',
      dateDemande: DateTime.now(),
      scoreAuMoment: scoreProv.score?.valeur ?? 0,
    ));

    if (mounted) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<LocaleProvider>().strings;
    final scoreProv = context.watch<ScoreProvider>();
    final score = scoreProv.score;

    return Scaffold(
      appBar: AppBar(
        title: Text(s['credit.add']!),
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.vertForet.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.vertForet.withValues(alpha: 0.2),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.score, color: AppColors.vertForet),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Votre score actuel',
                            style: TextStyle(color: Colors.grey)),
                        Text(
                          '${score?.valeur ?? 0} / 1000',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.vertForet,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              CustomTextField(
                label: '${s['credit.amount']!} souhaité (FCFA)',
                hintText: 'Ex: 500000',
                controller: _montantCtrl,
                keyboardType: TextInputType.number,
                prefixIcon: Icons.monetization_on,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Montant requis';
                  final n = double.tryParse(v);
                  if (n == null || n <= 0) return 'Montant invalide';
                  if (n < 50000) return 'Minimum : 50 000 FCFA';
                  if (n > 5000000) return 'Maximum : 5 000 000 FCFA';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              const Text('Durée de remboursement',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Row(
                children: [6, 12, 18, 24].map((mois) {
                  final selected = _dureeMois == mois;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => setState(() => _dureeMois = mois),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.vertForet
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.vertForet),
                        ),
                        child: Text(
                          '$mois mois',
                          style: TextStyle(
                            color:
                                selected ? AppColors.blanc : AppColors.vertForet,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              const Text('Motif de la demande',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _motif,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                ),
                items: CreditModel.motifs.map((m) {
                  return DropdownMenuItem(value: m, child: Text(m));
                }).toList(),
                onChanged: (v) => setState(() => _motif = v ?? _motif),
              ),
              if (_motif == 'Autre') ...[
                const SizedBox(height: 12),
                CustomTextField(
                  label: 'Précisez',
                  hintText: 'Description du motif',
                  controller: _autreMotifCtrl,
                ),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.vertForet,
                    foregroundColor: AppColors.blanc,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: AppColors.blanc,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'Soumettre la demande',
                          style: TextStyle(fontSize: 16),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
