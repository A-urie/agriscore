import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/locale_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _telephoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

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
              child: Column(
                children: [
                  // Logo
                  ClipOval(
                    child: Image.asset(
                      'assets/images/logo.png',
                      height: 80,
                      width: 80,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.eco,
                        size: 60,
                        color: AppColors.vertForet,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    AppConstants.appName,
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: AppColors.blanc,
                    ),
                  ),
                  const Text(
                    'Scoring agricole pour tous',
                    style: TextStyle(color: AppColors.blanc, fontSize: 14),
                  ),
                  const SizedBox(height: 40),

                  // Card login
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.blanc,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                          Text(
                            s['login.title']!,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppColors.vertForet,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),

                        // Téléphone
                        TextField(
                          controller: _telephoneController,
                          keyboardType: TextInputType.phone,
                          decoration: InputDecoration(
                            labelText: s['login.phone']!,
                            prefixIcon: const Icon(Icons.phone),
                            hintText: '+225 07 00 00 00 00',
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Mot de passe
                        TextField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          decoration: InputDecoration(
                            labelText: s['login.password']!,
                            prefixIcon: const Icon(Icons.lock),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                              ),
                              onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),

                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Contactez votre coopérative pour réinitialiser votre mot de passe'),
                                ),
                              );
                            },
                            child: const Text(
                              'Mot de passe oublié ?',
                              style: TextStyle(color: AppColors.vertForet),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Bouton connexion
                        ElevatedButton(
                          onPressed: auth.isLoading
                              ? null
                              : () async {
                                  try {
                                    final success = await auth.login(
                                      _telephoneController.text,
                                      _passwordController.text,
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
                                          content: Text(e.toString().replaceFirst('Exception: ', '')),
                                          backgroundColor: Colors.red,
                                        ),
                                      );
                                    }
                                  }
                                },
                          child: auth.isLoading
                              ? const CircularProgressIndicator(
                                  color: AppColors.blanc,
                                )
                              : Text(
                                  s['login.button']!,
                                  style: const TextStyle(fontSize: 16),
                                ),
                        ),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: () => context.push('/register'),
                          child: Text(
                            s['login.signup']!,
                            style: const TextStyle(
                              color: AppColors.vertForet,
                              fontWeight: FontWeight.bold,
                            ),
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
    );
  }
}
