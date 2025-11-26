class User {
  final String id;
  final String name;
  final String username;
  final String email;
  final String preferredLanguage;
  final String status;

  User({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    required this.preferredLanguage,
    this.status = 'offline',
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      preferredLanguage: json['preferredLanguage'] ?? 'en',
      status: json['status'] ?? 'offline',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'username': username,
      'email': email,
      'preferredLanguage': preferredLanguage,
      'status': status,
    };
  }

  User copyWith({
    String? id,
    String? name,
    String? username,
    String? email,
    String? preferredLanguage,
    String? status,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      username: username ?? this.username,
      email: email ?? this.email,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      status: status ?? this.status,
    );
  }
}

class Language {
  final String code;
  final String name;
  final String googleCode;

  Language({
    required this.code,
    required this.name,
    required this.googleCode,
  });

  factory Language.fromJson(Map<String, dynamic> json) {
    return Language(
      code: json['code'] ?? '',
      name: json['name'] ?? '',
      googleCode: json['googleCode'] ?? '',
    );
  }
}
