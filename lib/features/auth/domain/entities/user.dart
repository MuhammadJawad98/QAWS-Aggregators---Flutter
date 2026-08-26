class User {
  const User({
    required this.id,
    required this.name,
    required this.email,
    this.role = 'Cashier',
  });

  final String id;
  final String name;
  final String email;
  final String role;

  int get userId => int.tryParse(id) ?? 0;
}
