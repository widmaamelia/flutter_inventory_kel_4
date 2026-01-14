class User {
  int? id;
  String nama;
  String email;
  String role;
  String? password;
  String? createdAt;

  User({
    this.id,
    required this.nama,
    required this.email,
    required this.role,
    this.password,
    this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json['id'],
        nama: json['nama'],
        email: json['email'],
        role: json['role'],
        createdAt: json['created_at'],
      );

  Map<String, dynamic> toJson() => {
        'nama': nama,
        'email': email,
        'role': role,
        if (password != null && password!.isNotEmpty) 'password': password,
      };
}
