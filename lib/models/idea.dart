// lib/models/idea.dart

enum IdeaState { active, archived }

class Idea {
  final String id;
  String text;
  String notes;
  IdeaState state;
  final DateTime createdAt;
  DateTime updatedAt;

  Idea({
    required this.id,
    required this.text,
    this.notes = '',
    this.state = IdeaState.active,
    required this.createdAt,
    required this.updatedAt,
  });

  Idea copyWith({
    String? text,
    String? notes,
    IdeaState? state,
    DateTime? updatedAt,
  }) {
    return Idea(
      id: id,
      text: text ?? this.text,
      notes: notes ?? this.notes,
      state: state ?? this.state,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
