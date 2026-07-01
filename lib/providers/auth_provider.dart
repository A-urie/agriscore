import 'package:flutter/material.dart';
import '../core/constants/app_constants.dart';
import '../data/models/user_model.dart';
import '../data/services/local_storage_service.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _currentUser;
  bool _isLoading = false;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _currentUser != null;

  bool get isAgriculteur => _currentUser?.role == AppConstants.roleAgriculteur;
  bool get isAgentTerrain => _currentUser?.role == AppConstants.roleAgent;
  bool get isCooperative => _currentUser?.role == AppConstants.roleCooperative;
  bool get isAgentCredit => _currentUser?.role == AppConstants.roleCredit;
  bool get isAdmin => _currentUser?.role == AppConstants.roleAdmin;

  Future<bool> login(String telephone, String password) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1));

    if (password.isEmpty) {
      _isLoading = false;
      notifyListeners();
      throw Exception('Veuillez entrer votre mot de passe.');
    }

    // Seuls les utilisateurs enregistrés via Hive peuvent se connecter
    final stored = LocalStorageService.getUsers();
    final found = stored?.where((u) => u['telephone'] == telephone).toList() ?? [];

    if (found.isEmpty) {
      _isLoading = false;
      notifyListeners();
      throw Exception('Aucun compte trouvé avec ce numéro. Veuillez vous inscrire.');
    }

    final userData = found.first;
    if (userData['password'] != password) {
      _isLoading = false;
      notifyListeners();
      throw Exception('Mot de passe incorrect. Veuillez réessayer.');
    }

    _currentUser = UserModel.fromJson(userData);
    _isLoading = false;
    notifyListeners();
    return true;
  }

  Future<bool> register(
    String nom,
    String prenom,
    String telephone,
    String password, {
    String role = 'agriculteur',
  }) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1));

    // Vérifier si le téléphone existe déjà
    final existing = LocalStorageService.getUsers();
    if (existing != null && existing.any((u) => u['telephone'] == telephone)) {
      _isLoading = false;
      notifyListeners();
      throw Exception('Ce numéro est déjà utilisé. Veuillez vous connecter.');
    }

    final user = UserModel(
      id: 'u${DateTime.now().millisecondsSinceEpoch}',
      nom: nom,
      prenom: prenom,
      telephone: telephone,
      password: password,
      role: role,
    );
    await LocalStorageService.saveUser(user.toJson());
    _currentUser = user;
    _isLoading = false;
    notifyListeners();
    return true;
  }

  Future<void> updateCurrentUser(UserModel updated) async {
    _currentUser = updated;
    await LocalStorageService.saveUser(updated.toJson());
    notifyListeners();
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }
}
