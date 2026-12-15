enum Role { manager, renter }

class Profile {
  const Profile({
    required this.id,
    required this.name,
    required this.role,
    this.avatarPath,
  });

  final String id;
  final String name;
  final Role role;
  final String? avatarPath;
}
