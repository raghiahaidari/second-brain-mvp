// lib/widgets/swipe_card.dart

// import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/idea.dart';
import '../theme.dart';

enum SwipeDirection { left, right, up }

class SwipeCard extends StatefulWidget {
  final Idea idea;
  final VoidCallback onEngage;
  final VoidCallback onSkip;
  final VoidCallback onArchive;

  const SwipeCard({
    super.key,
    required this.idea,
    required this.onEngage,
    required this.onSkip,
    required this.onArchive,
  });

  @override
  State<SwipeCard> createState() => _SwipeCardState();
}

class _SwipeCardState extends State<SwipeCard>
    with SingleTickerProviderStateMixin {
  Offset _offset = Offset.zero;
  double _rotation = 0;
  bool _isDragging = false;
  late AnimationController _snapController;
  late Animation<Offset> _snapAnimation;

  static const double _swipeThreshold = 100;
  static const double _upThreshold = -80;

  @override
  void initState() {
    super.initState();
    _snapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  @override
  void dispose() {
    _snapController.dispose();
    super.dispose();
  }

  SwipeDirection? get _activeDirection {
    if (_offset.dy < _upThreshold && _offset.dy.abs() > _offset.dx.abs()) {
      return SwipeDirection.up;
    } else if (_offset.dx > _swipeThreshold) {
      return SwipeDirection.right;
    } else if (_offset.dx < -_swipeThreshold) {
      return SwipeDirection.left;
    }
    return null;
  }

  double get _labelOpacity {
    if (_activeDirection == SwipeDirection.up) {
      return ((_offset.dy.abs() - _upThreshold.abs()) / 40).clamp(0, 1);
    }
    return ((_offset.dx.abs() - 60) / 40).clamp(0, 1);
  }

  void _onPanStart(DragStartDetails _) {
    setState(() => _isDragging = true);
    _snapController.stop();
  }

  void _onPanUpdate(DragUpdateDetails d) {
    setState(() {
      _offset += d.delta;
      _rotation = (_offset.dx / 400) * 0.3;
    });
  }

  void _onPanEnd(DragEndDetails _) {
    setState(() => _isDragging = false);
    final dir = _activeDirection;
    if (dir != null) {
      _flyOut(dir);
    } else {
      _snapBack();
    }
  }

  void _snapBack() {
    final start = _offset;
    _snapAnimation = Tween<Offset>(begin: start, end: Offset.zero).animate(
      CurvedAnimation(parent: _snapController, curve: Curves.elasticOut),
    )..addListener(() => setState(() {
          _offset = _snapAnimation.value;
          _rotation = (_offset.dx / 400) * 0.3;
        }));
    _snapController.forward(from: 0);
  }

  void _flyOut(SwipeDirection dir) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    Offset target;
    switch (dir) {
      case SwipeDirection.right:
        target = Offset(screenWidth * 1.5, _offset.dy);
        break;
      case SwipeDirection.left:
        target = Offset(-screenWidth * 1.5, _offset.dy);
        break;
      case SwipeDirection.up:
        target = Offset(_offset.dx, -screenHeight);
        break;
    }
    final start = _offset;
    _snapAnimation = Tween<Offset>(begin: start, end: target).animate(
      CurvedAnimation(parent: _snapController, curve: Curves.easeInCubic),
    )..addListener(() => setState(() {
          _offset = _snapAnimation.value;
          _rotation = (_offset.dx / 400) * 0.3;
        }));
    _snapController.forward(from: 0).then((_) {
      switch (dir) {
        case SwipeDirection.right:
          widget.onEngage();
          break;
        case SwipeDirection.left:
          widget.onSkip();
          break;
        case SwipeDirection.up:
          widget.onArchive();
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final cardWidth = size.width - 48;
    final cardHeight = size.height * 0.48;

    return GestureDetector(
      onPanStart: _onPanStart,
      onPanUpdate: _onPanUpdate,
      onPanEnd: _onPanEnd,
      onTap: widget.onEngage,
      child: Transform(
        transform: Matrix4.identity()
          ..translate(_offset.dx, _offset.dy)
          ..rotateZ(_rotation),
        alignment: Alignment.bottomCenter,
        child: SizedBox(
          width: cardWidth,
          height: cardHeight,
          child: Stack(
            children: [
              // Card body
              _CardBody(
                idea: widget.idea,
                isDragging: _isDragging,
              ),
              // Labels
              if (_activeDirection == SwipeDirection.right)
                _SwipeLabel(
                  label: 'ENGAGE',
                  color: AppTheme.engageColor,
                  opacity: _labelOpacity,
                  alignment: Alignment.topLeft,
                  icon: Icons.bolt_rounded,
                ),
              if (_activeDirection == SwipeDirection.left)
                _SwipeLabel(
                  label: 'SKIP',
                  color: AppTheme.skipColor,
                  opacity: _labelOpacity,
                  alignment: Alignment.topRight,
                  icon: Icons.schedule_rounded,
                ),
              if (_activeDirection == SwipeDirection.up)
                _SwipeLabel(
                  label: 'ARCHIVE',
                  color: AppTheme.archiveColor,
                  opacity: _labelOpacity,
                  alignment: Alignment.topCenter,
                  icon: Icons.archive_rounded,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CardBody extends StatelessWidget {
  final Idea idea;
  final bool isDragging;

  const _CardBody({required this.idea, required this.isDragging});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        boxShadow: [
          BoxShadow(
            color: isDragging
                ? const Color(0x22000000)
                : const Color(0x10000000),
            blurRadius: isDragging ? 30 : 16,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: AppTheme.accent.withOpacity(isDragging ? 0.08 : 0.04),
            blurRadius: isDragging ? 40 : 20,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        child: Stack(
          children: [
            // Decorative top strip
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 6,
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppTheme.accent, Color(0xFF7B9FF5)],
                  ),
                ),
              ),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.fromLTRB(28, 36, 28, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Spacer(),
                  Text(
                    idea.text,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          height: 1.4,
                          letterSpacing: -0.3,
                        ),
                  ),
                  if (idea.notes.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      idea.notes,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                  const Spacer(),
                  Row(
                    children: [
                      Text(
                        _formatDate(idea.createdAt),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontSize: 12,
                              color: AppTheme.textHint,
                            ),
                      ),
                      const Spacer(),
                      Icon(
                        Icons.touch_app_rounded,
                        size: 16,
                        color: AppTheme.textHint,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'tap to expand',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.textHint,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}

class _SwipeLabel extends StatelessWidget {
  final String label;
  final Color color;
  final double opacity;
  final AlignmentGeometry alignment;
  final IconData icon;

  const _SwipeLabel({
    required this.label,
    required this.color,
    required this.opacity,
    required this.alignment,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Align(
        alignment: alignment,
        child: Opacity(
          opacity: opacity,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, color: Colors.white, size: 16),
                  const SizedBox(width: 5),
                  Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
