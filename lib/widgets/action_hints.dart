// lib/widgets/action_hints.dart

import 'package:flutter/material.dart';
import '../theme.dart';

class ActionHints extends StatelessWidget {
  const ActionHints({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _HintChip(
            icon: Icons.schedule_rounded,
            label: 'Skip',
            color: AppTheme.skipColor,
            subtitle: '← swipe left',
          ),
          _HintChip(
            icon: Icons.archive_rounded,
            label: 'Archive',
            color: AppTheme.archiveColor,
            subtitle: '↑ swipe up',
            isCenter: true,
          ),
          _HintChip(
            icon: Icons.bolt_rounded,
            label: 'Engage',
            color: AppTheme.engageColor,
            subtitle: 'swipe right →',
            isRight: true,
          ),
        ],
      ),
    );
  }
}

class _HintChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final String subtitle;
  final bool isCenter;
  final bool isRight;

  const _HintChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.subtitle,
    this.isCenter = false,
    this.isRight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: color,
            letterSpacing: 0.4,
          ),
        ),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 10,
            color: AppTheme.textHint,
          ),
        ),
      ],
    );
  }
}
