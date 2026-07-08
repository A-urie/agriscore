import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/models/parcelle_model.dart';
import '../../../data/models/recolte_model.dart';
import '../../../data/services/media_service.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/parcelle_provider.dart';
import '../../../providers/recolte_provider.dart';
import '../../../providers/locale_provider.dart';
import '../../widgets/custom_button.dart';

class RecolteScreen extends StatelessWidget {
  final String? parcelleId;

  const RecolteScreen({super.key, this.parcelleId});

  @override
  Widget build(BuildContext context) {
    return RecolteListScreen(parcelleId: parcelleId);
  }
}

class RecolteListScreen extends StatefulWidget {
  final String? parcelleId;

  const RecolteListScreen({super.key, this.parcelleId});

  @override
  State<RecolteListScreen> createState() => _RecolteListScreenState();
}

class _RecolteListScreenState extends State<RecolteListScreen> {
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

    var recoltes = recolteProv.getByAgriculteur(userId);
    if (widget.parcelleId != null) {
      recoltes = recoltes
          .where((r) => r.parcelleId == widget.parcelleId)
          .toList();
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(s['recolte.title']!),
        actions: [
          if (widget.parcelleId == null) ...[
            IconButton(
              icon: const Icon(Icons.history),
              onPressed: () {
                context.push('/recolte-history');
              },
              tooltip: 'Historique',
            ),
            IconButton(
              icon: const Icon(Icons.bar_chart),
              onPressed: () => _showStats(context, recoltes),
              tooltip: 'Statistiques',
            ),
          ],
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
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.vertForet,
        child: const Icon(Icons.add, color: AppColors.blanc),
        onPressed: () => _ajouterRecolte(context),
      ),
      body: recolteProv.isLoading
          ? const Center(child: CircularProgressIndicator())
          : recoltes.isEmpty
              ? _emptyState(context)
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: recoltes.length,
                  itemBuilder: (context, index) =>
                      _RecolteCard(recolte: recoltes[index]),
                ),
    );
  }

  Widget _emptyState(BuildContext context) {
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
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => _ajouterRecolte(context),
            child: const Text('Enregistrer une récolte'),
          ),
        ],
      ),
    );
  }

  void _ajouterRecolte(BuildContext context) {
    context.push('/add-recolte');
  }

  void _showStats(BuildContext context, List<RecolteModel> recoltes) {
    final validees = recoltes.where((r) => r.estValidee).toList();
    final totalKg = validees.fold(0.0, (s, r) => s + r.quantiteKg);
    final totalFcfa = validees.fold(0.0, (s, r) => s + r.prixTotal);

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Statistiques des récoltes',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _StatRow(
                label: 'Total récoltes',
                value: '${recoltes.length}'),
            _StatRow(
                label: 'Récoltes validées',
                value: '${validees.length}'),
            _StatRow(label: 'Quantité totale', value: '${totalKg.toStringAsFixed(0)} kg'),
            _StatRow(
                label: 'Revenu total',
                value: '${totalFcfa.toStringAsFixed(0)} FCFA'),
          ],
        ),
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  final String label;
  final String value;

  const _StatRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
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

class _RecolteCard extends StatelessWidget {
  final RecolteModel recolte;

  const _RecolteCard({required this.recolte});

  Color get _statutColor {
    switch (recolte.statut) {
      case RecolteStatut.validee:
        return AppColors.vertForet;
      case RecolteStatut.rejetee:
        return AppColors.rouge;
      case RecolteStatut.enAttente:
        return AppColors.orange;
    }
  }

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
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${recolte.quantiteKg.toStringAsFixed(0)} kg',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _statutColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _statutColor),
                  ),
                  child: Text(
                    recolte.statutLabel,
                    style: TextStyle(
                        color: _statutColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${recolte.prixVente.toStringAsFixed(0)} FCFA/kg',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            Text(
              'Total : ${recolte.prixTotal.toStringAsFixed(0)} FCFA',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(
              '${recolte.dateRecolte.day}/${recolte.dateRecolte.month}/${recolte.dateRecolte.year}',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
            if (recolte.motifRejet != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'Motif : ${recolte.motifRejet}',
                  style: const TextStyle(
                      color: AppColors.rouge, fontSize: 12),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class AddRecolteScreen extends StatefulWidget {
  final String? parcelleId;
  final String? agriculteurId;

  const AddRecolteScreen({super.key, this.parcelleId, this.agriculteurId});

  @override
  State<AddRecolteScreen> createState() => _AddRecolteScreenState();
}

class _AddRecolteScreenState extends State<AddRecolteScreen> {
  final _formKey = GlobalKey<FormState>();
  final _quantiteController = TextEditingController();
  final _prixController = TextEditingController();
  final _notesController = TextEditingController();

  final MediaService _mediaService = MediaService();

  ParcelleModel? _selectedParcelle;
  DateTime _dateRecolte = DateTime.now();
  String? _photoPath;
  double? _photoLatitude;
  double? _photoLongitude;
  bool _isCapturing = false;

  @override
  void initState() {
    super.initState();
    if (widget.parcelleId != null) {
      final parcelles = context.read<ParcelleProvider>().parcelles;
      _selectedParcelle = parcelles
          .where((p) => p.id == widget.parcelleId)
          .firstOrNull;
    }
  }

  Future<void> _capturePhotoWithLocation() async {
    setState(() => _isCapturing = true);
    try {
      final result = await _mediaService.capturePhotoWithLocation();
      if (result != null) {
        setState(() {
          _photoPath = result.photoPath;
          _photoLatitude = result.latitude;
          _photoLongitude = result.longitude;
        });
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Erreur lors de la capture'),
            backgroundColor: AppColors.rouge,
          ),
        );
      }
    } finally {
      setState(() => _isCapturing = false);
    }
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateRecolte,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _dateRecolte = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<LocaleProvider>().strings;
    final auth = context.read<AuthProvider>();
    final agriculteurId = widget.agriculteurId ?? auth.currentUser?.id ?? '';
    final parcelles = context.watch<ParcelleProvider>().parcelles;
    final parcellesAgriculteur =
        parcelles.where((p) => p.agriculteurId == agriculteurId).toList();

    return Scaffold(
      appBar: AppBar(title: Text(s['recolte.add']!)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Informations de la récolte',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),

              DropdownButtonFormField<ParcelleModel>(
                value: _selectedParcelle,
                decoration: InputDecoration(
                  labelText: 'Parcelle',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                hint: const Text('Sélectionnez une parcelle'),
                items: parcellesAgriculteur
                    .map((p) => DropdownMenuItem(
                          value: p,
                          child: Text(p.nom ?? p.typeCulture),
                        ))
                    .toList(),
                onChanged: (v) => setState(() => _selectedParcelle = v),
                validator: (v) => v == null ? s['required']! : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _quantiteController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: '${s['recolte.quantity']!} (kg)',
                  prefixIcon: const Icon(Icons.monitor_weight),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? s['required']! : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _prixController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Prix de vente (FCFA/kg)',
                  prefixIcon: Icon(Icons.monetization_on),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? s['required']! : null,
              ),
              const SizedBox(height: 16),

              InkWell(
                onTap: _selectDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Date de récolte',
                    prefixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(
                    '${_dateRecolte.day}/${_dateRecolte.month}/${_dateRecolte.year}',
                  ),
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Notes (optionnel)',
                  prefixIcon: Icon(Icons.notes),
                ),
              ),
              const SizedBox(height: 24),

              const Text('Photo preuve',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _photoPath != null
                      ? AppColors.vertForet.withValues(alpha: 0.05)
                      : Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _photoPath != null
                        ? AppColors.vertForet.withValues(alpha: 0.3)
                        : Colors.grey.shade300,
                  ),
                ),
                child: Column(
                  children: [
                    if (_photoPath != null) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          File(_photoPath!),
                          height: 140,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.broken_image,
                            size: 48,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (_photoLatitude != null &&
                          _mediaService.hasValidLocation(
                              _photoLatitude!, _photoLongitude!))
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.gps_fixed,
                                size: 14, color: AppColors.vertForet),
                            const SizedBox(width: 4),
                            Text(
                              '${_photoLatitude!.toStringAsFixed(4)}, ${_photoLongitude!.toStringAsFixed(4)}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.vertForet,
                              ),
                            ),
                          ],
                        ),
                      const SizedBox(height: 8),
                    ],
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _isCapturing
                            ? null
                            : _capturePhotoWithLocation,
                        icon: _isCapturing
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.blanc,
                                ),
                              )
                            : const Icon(Icons.camera_alt),
                        label: Text(_photoPath != null
                            ? 'Reprendre la photo'
                            : s['profile.camera']!),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.vertForet,
                          foregroundColor: AppColors.blanc,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              CustomButton(
                label: '${s['save']!} la récolte',
                icon: Icons.save,
                onPressed: () async {
                  if (!_formKey.currentState!.validate()) return;

                  final quantite =
                      double.tryParse(_quantiteController.text) ?? 0;
                  final prix =
                      double.tryParse(_prixController.text) ?? 0;

                  final recolte = RecolteModel(
                    id: 'r${DateTime.now().millisecondsSinceEpoch}',
                    parcelleId: _selectedParcelle!.id,
                    agriculteurId: agriculteurId,
                    quantiteKg: quantite,
                    prixVente: prix,
                    dateRecolte: _dateRecolte,
                    photoUrl: _photoPath,
                    latitude: _photoLatitude,
                    longitude: _photoLongitude,
                    notes: _notesController.text.isNotEmpty
                        ? _notesController.text
                        : null,
                    syncStatus: SyncStatus.pending,
                  );

                  final messenger = ScaffoldMessenger.of(context);
                  final navigator = Navigator.of(context);

                  await context
                      .read<RecolteProvider>()
                      .addRecolte(recolte);

                  messenger.showSnackBar(
                    const SnackBar(
                      content: Text('Récolte enregistrée avec succès'),
                      backgroundColor: AppColors.vertForet,
                    ),
                  );
                  navigator.pop();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
