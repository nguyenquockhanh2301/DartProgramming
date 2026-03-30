class UserRecord {
  UserRecord({
    required this.id,
    required this.name,
    this.email,
    this.country,
  });

  final String id;
  final String name;
  final String? email;
  final String? country;

  factory UserRecord.fromJson(Map<String, dynamic> json) {
    final dynamic rawId = json['id'];
    final dynamic rawName = json['name'];
    if (rawId is! String || rawId.trim().isEmpty) {
      throw const FormatException('Invalid user id');
    }
    if (rawName is! String || rawName.trim().isEmpty) {
      throw const FormatException('Invalid user name');
    }

    return UserRecord(
      id: rawId.trim(),
      name: rawName.trim(),
      email: json['email'] is String ? (json['email'] as String).trim() : null,
      country: json['country'] is String ? (json['country'] as String).trim() : null,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'email': email,
      'country': country,
    };
  }
}
