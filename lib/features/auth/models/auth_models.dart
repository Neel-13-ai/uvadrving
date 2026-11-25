class LoginRequest {
  final String userName;
  final String password;

  const LoginRequest({
    required this.userName,
    required this.password,
  });

  Map<String, dynamic> toJson() => {
        'userName': userName,
        'password': password,
      };
}

class LoginResponse {
  final String? token;
  final int? userId;
  final String? userName;
  final String? fullName;

  const LoginResponse({
    this.token,
    this.userId,
    this.userName,
    this.fullName,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      token: (json['token'] ?? json['accessToken']) as String?,
      userId: json['userId'] as int?,
      userName: json['userName'] as String?,
      fullName: json['fullName'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'token': token,
        'accessToken': token,
        'userId': userId,
        'userName': userName,
        'fullName': fullName,
      };
}
