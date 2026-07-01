import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/locale_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _prenomController = TextEditingController();
  final _telephoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  String _selectedRole = 'agriculteur';

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final s = context.watch<LocaleProvider>().strings;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.vertForet, AppColors.vertCroissance],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    ClipOval(
                      child: Image.asset(
                        'assets/images/logo.png',
                        height: 60,
                        width: 60,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.eco,
                          size: 40,
                          color: AppColors.vertForet,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      s['register.title']!,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.blanc,
                      ),
                    ),
                    const SizedBox(height: 32),
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppColors.blanc,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        children: [
                          CustomTextField(
                            controller: _nomController,
                            label: s['register.name']!,
                            prefixIcon: Icons.person,
                            validator: (v) =>
                                v == null || v.isEmpty ? s['required']! : null,
                          ),
                          const SizedBox(height: 12),
                          CustomTextField(
                            controller: _prenomController,
                            label: s['register.firstname']!,
                            prefixIcon: Icons.person_outline,
                            validator: (v) =>
                                v == null || v.isEmpty ? s['required']! : null,
                          ),
                          const SizedBox(height: 12),
                          CustomTextField(
                            controller: _telephoneController,
                            label: s['register.phone']!,
                            prefixIcon: Icons.phone,
                            keyboardType: TextInputType.phone,
                            hintText: '+225 07 00 00 00 00',
                            validator: (v) =>
                                v == null || v.isEmpty ? s['required']! : null,
                          ),
                          const SizedBox(height: 12),
                          CustomTextField(
                            controller: _passwordController,
                            label: s['register.password']!,
                            prefixIcon: Icons.lock,
                            obscureText: _obscurePassword,
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                              ),
                              onPressed: () => setState(
                                  () => _obscurePassword = !_obscurePassword),
                            ),
                            validator: (v) => v == null || v.length < 6
                                ? 'Minimum 6 caractères'
                                : null,
                          ),
                          const SizedBox(height: 12),
                          CustomTextField(
                            controller: _confirmController,
                            label: 'Confirmer le mot de passe',
                            prefixIcon: Icons.lock_outline,
                            obscureText: _obscureConfirm,
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscureConfirm
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                              ),
                              onPressed: () => setState(
                                  () => _obscureConfirm = !_obscureConfirm),
                            ),
                            validator: (v) =>
                                v != _passwordController.text
                                    ? 'Les mots de passe ne correspondent pas'
                                    : null,
                          ),
                          const SizedBox(height: 16),
                          InputDecorator(
                            decoration: InputDecoration(
                              labelText: 'Rôle',
                              prefixIcon: const Icon(Icons.badge),
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12)),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _selectedRole,
                                isExpanded: true,
                                items: const [
                                  DropdownMenuItem(
                                      value: 'agriculteur',
                                      child: Text('Agriculteur')),
                                  DropdownMenuItem(
                                      value: 'agent_terrain',
                                      child: Text('Agent de terrain')),
                                  DropdownMenuItem(
                                      value: 'cooperative',
                                      child: Text('Coopérative')),
                                  DropdownMenuItem(
                                      value: 'agent_credit',
                                      child: Text('Agent de crédit')),
                                ],
                                onChanged: (v) =>
                                    setState(() => _selectedRole = v!),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          CustomButton(
                            label: s['register.button']!,
                            isLoading: auth.isLoading,
                            onPressed: auth.isLoading
                                ? null
                                : () async {
                                    if (!_formKey.currentState!.validate()) return;
                                    try {
                                      final success = await auth.register(
                                        _nomController.text,
                                        _prenomController.text,
                                        _telephoneController.text,
                                        _passwordController.text,
                                        role: _selectedRole,
                                      );
                                      if (success && context.mounted) {
                                        if (auth.isAgentTerrain) {
                                          context.go('/agent-dashboard');
                                        } else if (auth.isCooperative) {
                                          context.go('/cooperative-dashboard');
                                        } else if (auth.isAgentCredit) {
                                          context.go('/credit-validation');
                                        } else if (auth.isAdmin) {
                                          context.go('/admin-dashboard');
                                        } else {
                                          context.go('/dashboard');
                                        }
                                      }
                                    } catch (e) {
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text(e
                                                .toString()
                                                .replaceFirst('Exception: ', '')),
                                            backgroundColor: Colors.red,
                                          ),
                                        );
                                      }
                                    }
                                  },
                          ),
                          const SizedBox(height: 12),
                          TextButton(
                            onPressed: () => context.push('/login'),
                            child: Text(
                              '${s['register.has_account']!}${s['register.login']!}',
                              style: const TextStyle(color: AppColors.vertForet),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
