class UserModel {
  final String id;
  final String nom;
  final String prenom;
  final String telephone;
  final String role;
  final String? photoUrl;
  final String? password;

  UserModel({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.telephone,
    required this.role,
    this.photoUrl,
    this.password,
  });

  UserModel copyWith({
    String? nom,
    String? prenom,
    String? telephone,
    String? role,
    String? photoUrl,
    String? password,
  }) =>
      UserModel(
        id: id,
        nom: nom ?? this.nom,
        prenom: prenom ?? this.prenom,
        telephone: telephone ?? this.telephone,
        role: role ?? this.role,
        photoUrl: photoUrl ?? this.photoUrl,
        password: password ?? this.password,
      );

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: json['id'],
    nom: json['nom'],
    prenom: json['prenom'],
    telephone: json['telephone'],
    role: json['role'],
    photoUrl: json['photo_url'],
    password: json['password'],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'nom': nom,
    'prenom': prenom,
    'telephone': telephone,
    'role': role,
    'photo_url': photoUrl,
    'password': password,
  };
}
