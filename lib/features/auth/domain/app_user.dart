import 'package:equatable/equatable.dart';

class AppUser extends Equatable {
  const AppUser({
    required this.id,
    required this.email,
    required this.displayName,
    required this.isEmailVerified,
    required this.isGuest,
  });

  final String id;
  final String email;
  final String displayName;
  final bool isEmailVerified;
  final bool isGuest;

  AppUser copyWith({
    String? id,
    String? email,
    String? displayName,
    bool? isEmailVerified,
    bool? isGuest,
  }) {
    return AppUser(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      isGuest: isGuest ?? this.isGuest,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'email': email,
    'displayName': displayName,
    'isEmailVerified': isEmailVerified,
    'isGuest': isGuest,
  };

  factory AppUser.fromJson(Map<dynamic, dynamic> json) {
    return AppUser(
      id: json['id'] as String,
      email: json['email'] as String? ?? '',
      displayName: json['displayName'] as String? ?? 'Eco Explorer',
      isEmailVerified: json['isEmailVerified'] as bool? ?? false,
      isGuest: json['isGuest'] as bool? ?? false,
    );
  }

  @override
  List<Object?> get props => [id, email, displayName, isEmailVerified, isGuest];
}
