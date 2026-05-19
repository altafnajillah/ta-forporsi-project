class User {
  final int id;
  final String name;
  final String email;
  final String role;
  final int? schoolId;
  final int? sppgId;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.schoolId,
    this.sppgId,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      role: json['role'],
      schoolId: json['school_id'],
      sppgId: json['sppg_id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'school_id': schoolId,
      'sppg_id': sppgId,
    };
  }
}
