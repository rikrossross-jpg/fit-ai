// lib/models/user.dart
class User {
  final int? id;
  final String email;
  final double? height;
  final double? weight;
  final String? gender;
  final String? goal;
  final DateTime createdAt;

  User({
    this.id,
    required this.email,
    this.height,
    this.weight,
    this.gender,
    this.goal,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'height': height,
      'weight': weight,
      'gender': gender,
      'goal': goal,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory User.fromJson(Map<String, dynamic> json) {
    DateTime? created;
    final raw = json['createdAt'];
    if (raw is String) {
      created = DateTime.tryParse(raw);
    }
    return User(
      id: json['id'] != null ? (json['id'] as num).toInt() : null,
      email: json['email'] as String,
      height: (json['height'] as num?)?.toDouble(),
      weight: (json['weight'] as num?)?.toDouble(),
      gender: json['gender'] as String?,
      goal: json['goal'] as String?,
      createdAt: created ?? DateTime.now(),
    );
  }

  /// Ответ API (`createdAt` в camelCase).
  factory User.fromApiJson(Map<String, dynamic> json) {
    DateTime? created;
    final raw = json['createdAt'] ?? json['created_at'];
    if (raw is String) {
      created = DateTime.tryParse(raw);
    }
    return User(
      id: json['id'] != null ? (json['id'] as num).toInt() : null,
      email: json['email'] as String,
      height: (json['height'] as num?)?.toDouble(),
      weight: (json['weight'] as num?)?.toDouble(),
      gender: json['gender'] as String?,
      goal: json['goal'] as String?,
      createdAt: created ?? DateTime.now(),
    );
  }

  User copyWith({
    int? id,
    String? email,
    double? height,
    double? weight,
    String? gender,
    String? goal,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      gender: gender ?? this.gender,
      goal: goal ?? this.goal,
      createdAt: createdAt,
    );
  }

  bool get isProfileComplete {
    return height != null && weight != null && gender != null && goal != null;
  }
}
