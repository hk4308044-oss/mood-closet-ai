/// User profile dummy data structure.
class UserProfile {
  final String name;
  final String email;
  final String title;
  final String membership;
  final String avatarPath;

  const UserProfile({
    required this.name,
    required this.email,
    required this.title,
    required this.membership,
    required this.avatarPath,
  });

  static UserProfile get currentUser => const UserProfile(
        name: 'Hareem',
        email: 'hareem@example.com',
        title: 'Fashion Enthusiast',
        membership: 'Gold Member',
        avatarPath: 'assets/images/user_avatar.png',
      );
}
