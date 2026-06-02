import 'package:equatable/equatable.dart';

enum ChallengeCadence { daily, weekly, monthly }

class Challenge extends Equatable {
  const Challenge({
    required this.id,
    required this.title,
    required this.description,
    required this.cadence,
    required this.xp,
    required this.progress,
    required this.target,
    required this.badge,
  });

  final String id;
  final String title;
  final String description;
  final ChallengeCadence cadence;
  final int xp;
  final int progress;
  final int target;
  final String badge;

  double get completion => target <= 0 ? 0 : (progress / target).clamp(0, 1);

  Challenge copyWith({int? progress}) {
    return Challenge(
      id: id,
      title: title,
      description: description,
      cadence: cadence,
      xp: xp,
      progress: progress ?? this.progress,
      target: target,
      badge: badge,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'cadence': cadence.name,
    'xp': xp,
    'progress': progress,
    'target': target,
    'badge': badge,
  };

  factory Challenge.fromJson(Map<dynamic, dynamic> json) {
    return Challenge(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      cadence: ChallengeCadence.values.byName(json['cadence'] as String),
      xp: json['xp'] as int,
      progress: json['progress'] as int,
      target: json['target'] as int,
      badge: json['badge'] as String,
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    cadence,
    xp,
    progress,
    target,
    badge,
  ];
}
