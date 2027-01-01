class UserModel {
  const UserModel({
    required this.displayName,
    required this.email,
    required this.token,
  });

  final String displayName;
  final String email;
  final String token;

  factory UserModel.fromJson(dynamic json) {
    if (json is! Map) {
      throw const FormatException('Unexpected account response format');
    }
    return UserModel(
      displayName: json['displayName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      token: json['token'] as String? ?? '',
    );
  }
}
