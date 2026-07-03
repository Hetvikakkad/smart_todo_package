import 'package:equatable/equatable.dart';

/// Represents a person who can be assigned to a task.
class Assignee extends Equatable {
  const Assignee({
    required this.id,
    required this.name,
    this.email,
  });

  final String id;
  final String name;
  final String? email;

  factory Assignee.fromJson(Map<String, dynamic> json) {
    return Assignee(
      id: json['id']?.toString() ?? '',
      name: json['name'] as String? ?? '',
      email: json['email'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        if (email != null) 'email': email,
      };

  @override
  List<Object?> get props => [id, name, email];
}
