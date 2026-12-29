class AppUser {
  const AppUser({required this.id, required this.username});

  final int id;
  final String username;

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        id: (json['id'] as num).toInt(),
        username: json['username'] as String,
      );
}
