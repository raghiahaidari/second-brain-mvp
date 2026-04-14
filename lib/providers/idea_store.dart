// lib/providers/idea_store.dart

import 'package:flutter/foundation.dart';
import '../models/idea.dart';

class IdeaStore extends ChangeNotifier {
  final List<Idea> _ideas = [];

  /// Active ideas (not archived), in rotation order
  List<Idea> get activeIdeas =>
      _ideas.where((i) => i.state == IdeaState.active).toList();

  /// Archived ideas
  List<Idea> get archivedIdeas =>
      _ideas.where((i) => i.state == IdeaState.archived).toList();

  /// The idea currently shown on top of the stack
  Idea? get currentIdea => activeIdeas.isNotEmpty ? activeIdeas.first : null;

  // ── Actions ───────────────────────────────────────────────────────────────

  void addIdea(String text) {
    final now = DateTime.now();
    final idea = Idea(
      id: now.microsecondsSinceEpoch.toString(),
      text: text.trim(),
      createdAt: now,
      updatedAt: now,
    );
    _ideas.insert(0, idea);
    notifyListeners();
  }

  /// Skip: move current idea to end of active pool
  void skipIdea(Idea idea) {
    final idx = _ideas.indexOf(idea);
    if (idx == -1) return;
    _ideas.removeAt(idx);
    _ideas.add(idea);
    notifyListeners();
  }

  /// Archive: remove from active pool
  void archiveIdea(Idea idea) {
    final idx = _ideas.indexOf(idea);
    if (idx == -1) return;
    _ideas[idx] = idea.copyWith(
      state: IdeaState.archived,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
  }

  /// Restore an archived idea back to active
  void restoreIdea(Idea idea) {
    final idx = _ideas.indexOf(idea);
    if (idx == -1) return;
    _ideas[idx] = idea.copyWith(
      state: IdeaState.active,
      updatedAt: DateTime.now(),
    );
    // Move restored idea to front
    final restored = _ideas.removeAt(idx);
    _ideas.insert(0, restored);
    notifyListeners();
  }

  /// Update idea text and notes
  void updateIdea(Idea idea, {String? text, String? notes}) {
    final idx = _ideas.indexOf(idea);
    if (idx == -1) return;
    _ideas[idx] = idea.copyWith(
      text: text,
      notes: notes,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
  }

  /// Delete permanently
  void deleteIdea(Idea idea) {
    _ideas.remove(idea);
    notifyListeners();
  }

  // ── Seed data (for demo) ──────────────────────────────────────────────────
  void seedDemoIdeas() {
    if (_ideas.isNotEmpty) return;
    final demoTexts = [
      'Build a habit tracker that rewards streaks with generative art',
      'Write a short story from the perspective of a forgotten library book',
      'Create a morning routine that starts with 5 minutes of silence',
      'Design a font inspired by ocean waves',
      'Start a podcast about unexpected connections between different fields',
    ];
    for (final t in demoTexts.reversed) {
      addIdea(t);
    }
  }
}
