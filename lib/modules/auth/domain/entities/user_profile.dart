class UserProfile {
  final String id;
  final String firstname;
  final String lastname;
  final String phone;
  final DateTime createdAt;
  final DateTime updatedAt;

  const UserProfile({
    required this.id,
    required this.firstname,
    required this.lastname,
    required this.phone,
    required this.createdAt,
    required this.updatedAt,
  });

  String get fullName => '$firstname $lastname';
}
