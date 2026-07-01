class AppConstants {
  static const String appName = 'AgriScore';
  static const String baseUrl = 'http://localhost:8000/api';

  // Rôles
  static const String roleAgriculteur = 'agriculteur';
  static const String roleAgent = 'agent_terrain';
  static const String roleCooperative = 'cooperative';
  static const String roleCredit = 'agent_credit';
  static const String roleAdmin = 'administrateur';

  // Score
  static const int scoreMax = 1000;
  static const int scoreSeuilFaible = 400;
  static const int scoreSeuilMoyen = 700;
}
