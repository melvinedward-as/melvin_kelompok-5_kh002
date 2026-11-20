class Admin {
  final int id;
  final String name;
  final String email;
  final String department;

  Admin({
    required this.id,
    required this.name,
    required this.email,
    required this.department,
  });

  factory Admin.fromJson(Map<String, dynamic> json) {
    return Admin(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      // Mengambil nama perusahaan dari API sebagai department
      department: json['company'] != null
          ? (json['company']['name'] ?? 'IT Department')
          : (json['department'] ?? 'IT Department'),
    );
  }
}