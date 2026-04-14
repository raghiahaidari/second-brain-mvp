// lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import '../models/idea.dart';
import '../providers/idea_store.dart';
import '../theme.dart';
import '../widgets/swipe_card.dart';
import '../widgets/action_hints.dart';
import '../widgets/add_idea_sheet.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final IdeaStore store;

  const HomeScreen({super.key, required this.store});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  // Key to force rebuild of swipe card after action
  int _cardKey = 0;

  void _onEngage(Idea idea) {
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (_) => DetailScreen(idea: idea, store: widget.store),
          ),
        )
        .then((_) => setState(() {}));
  }

  void _onSkip(Idea idea) {
    widget.store.skipIdea(idea);
    setState(() => _cardKey++);
  }

  void _onArchive(Idea idea) {
    widget.store.archiveIdea(idea);
    _showSnackBar('Idea archived', () => widget.store.restoreIdea(idea));
    setState(() => _cardKey++);
  }

  void _showSnackBar(String msg, VoidCallback? undo) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        action: undo != null
            ? SnackBarAction(
                label: 'Undo',
                onPressed: () {
                  undo();
                  setState(() {});
                },
              )
            : null,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (_, __) {
        final ideas = widget.store.activeIdeas;
        final current = widget.store.currentIdea;

        return Scaffold(
          backgroundColor: AppTheme.bg,
          appBar: AppBar(
            title: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: AppTheme.accent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.psychology_rounded,
                      color: Colors.white, size: 16),
                ),
                const SizedBox(width: 10),
                const Text('Second Brain'),
              ],
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: TextButton.icon(
                  onPressed: () => Navigator.of(context)
                      .pushNamed('/archive')
                      .then((_) => setState(() {})),
                  icon: const Icon(Icons.archive_outlined, size: 18),
                  label: Text(
                    '${widget.store.archivedIdeas.length}',
                    style: const TextStyle(fontSize: 13),
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: AppTheme.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => showAddIdeaSheet(
              context,
              (text) {
                widget.store.addIdea(text);
                setState(() {});
              },
            ),
            tooltip: 'Add idea',
            child: const Icon(Icons.add_rounded, size: 28),
          ),
          body: Column(
            children: [
              // Counter bar
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: Row(
                  children: [
                    _CountBadge(
                      count: ideas.length,
                      label: ideas.length == 1 ? 'idea' : 'ideas',
                      color: AppTheme.accent,
                    ),
                    const Spacer(),
                    if (ideas.length > 1)
                      Text(
                        '${ideas.length - 1} more waiting',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textHint,
                        ),
                      ),
                  ],
                ),
              ),
              // Main swipe area
              Expanded(
                child: current == null
                    ? _EmptyState(
                        onAdd: () => showAddIdeaSheet(
                          context,
                          (text) {
                            widget.store.addIdea(text);
                            setState(() {});
                          },
                        ),
                      )
                    : Column(
                        children: [
                          const SizedBox(height: 8),
                          // Background peek cards
                          Expanded(
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                // Third card (farthest)
                                if (ideas.length > 2)
                                  Positioned(
                                    top: 16,
                                    child: _PeekCard(
                                      scale: 0.90,
                                      opacity: 0.4,
                                      translateY: 0,
                                    ),
                                  ),
                                // Second card
                                if (ideas.length > 1)
                                  Positioned(
                                    top: 8,
                                    child: _PeekCard(
                                      scale: 0.95,
                                      opacity: 0.65,
                                      translateY: 0,
                                    ),
                                  ),
                                // Top swipeable card
                                Positioned(
                                  top: 0,
                                  child: SwipeCard(
                                    key: ValueKey('card_$_cardKey'),
                                    idea: current,
                                    onEngage: () => _onEngage(current),
                                    onSkip: () => _onSkip(current),
                                    onArchive: () => _onArchive(current),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          const ActionHints(),
                          const SizedBox(height: 32),
                        ],
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PeekCard extends StatelessWidget {
  final double scale;
  final double opacity;
  final double translateY;

  const _PeekCard({
    required this.scale,
    required this.opacity,
    required this.translateY,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final cardWidth = (size.width - 48) * scale;
    final cardHeight = size.height * 0.48;

    return Transform.translate(
      offset: Offset(0, translateY),
      child: Opacity(
        opacity: opacity,
        child: Container(
          width: cardWidth,
          height: cardHeight,
          decoration: BoxDecoration(
            color: AppTheme.cardBg,
            borderRadius: BorderRadius.circular(AppTheme.radiusCard),
            boxShadow: [
              BoxShadow(
                color: const Color(0x08000000),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CountBadge extends StatelessWidget {
  final int count;
  final String label;
  final Color color;

  const _CountBadge({
    required this.count,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$count',
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onAdd;

  const _EmptyState({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppTheme.accentLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.psychology_rounded,
                color: AppTheme.accent,
                size: 36,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Your mind is clear',
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'Add your first idea and let it swirl around in the pool.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Capture an Idea'),
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.accent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                    horizontal: 28, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(AppTheme.radiusButton),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
