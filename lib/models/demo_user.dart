enum UserRole { candidate, company }

class DemoUser {
  final String id;
  final String email;
  final String password;
  final UserRole role;
  final String name;
  const DemoUser({
    required this.id,
    required this.email,
    required this.password,
    required this.role,
    required this.name,
  });

  factory DemoUser.fromJson(Map<String, dynamic> json) {
    return DemoUser(
      id: json['id'] as String,
      email: json['email'] as String,
      password: json['password'] as String,
      role: json['role'] == 'company' ? UserRole.company : UserRole.candidate,
      name: json['name'] as String,
    );
  }
}
