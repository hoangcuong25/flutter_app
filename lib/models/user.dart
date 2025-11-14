class User {
  final int? id;
  final String username;
  final String passwordHash;

  User({this.id, required this.username, required this.passwordHash});

  Map<String, dynamic> toMap() => {
    'id': id,
    'username': username,
    'password_hash': passwordHash,
  };

  factory User.fromMap(Map<String, dynamic> m) => User(
    id: m['id'] as int?,
    username: m['username'] as String,
    passwordHash: m['password_hash'] as String,
  );
}