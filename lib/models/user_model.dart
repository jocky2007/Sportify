/// A signed-in user (name + email only; the password is never kept here).
class UserModel {
  final String name;
  final String email;
  final bool isDemo;

  const UserModel({
    required this.name,
    required this.email,
    this.isDemo = false,
  });
}
