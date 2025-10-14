class UserModel {
  final String uid;
  final String email;
  final String displayName;
  final String photoURL;
  final String role; // 'user' o 'collaborator'

  UserModel({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.photoURL,
    required this.role,
  });

  // Método para convertir un UserModel a un mapa (para Firestore)
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'photoURL': photoURL,
      'role': role,
    };
  }
}

