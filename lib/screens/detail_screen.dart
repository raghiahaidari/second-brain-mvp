// lib/screens/detail_screen.dart

import 'package:flutter/material.dart';
import '../models/idea.dart';
import '../providers/idea_store.dart';
import '../theme.dart';

class DetailScreen extends StatefulWidget {
  final Idea idea;
  final IdeaStore store;

  const DetailScreen({super.key, required this.idea, required this.store});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late final TextEditingController _textController;
  late final TextEditingController _notesController;
  bool _isEditing = false;
  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: widget.idea.text);
    _notesController = TextEditingController(text: widget.idea.notes);
    _textController.addListener(_onChanged);
    _notesController.addListener(_onChanged);
  }

  void _onChanged() {
    final changed = _textController.text != widget.idea.text ||
        _notesController.text != widget.idea.notes;
    if (changed != _hasChanges) {
      setState(() => _hasChanges = changed);
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _save() {
    widget.store.updateIdea(
      widget.idea,
      text: _textController.text.trim(),
      notes: _notesController.text.trim(),
    );
    setState(() {
      _isEditing = false;
      _hasChanges = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Idea saved'),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _archive() {
    widget.store.archiveIdea(widget.idea);
    Navigator.of(context).pop();
  }

  void _delete() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text('Delete idea?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context); // close dialog
              widget.store.deleteIdea(widget.idea);
              Navigator.pop(context); // go back
            },
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.archiveColor,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Idea'),
        actions: [
          if (_hasChanges)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilledButton(
                onPressed: _save,
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.accent,
                  foregroundColor: Colors.white,
                  visualDensity: VisualDensity.compact,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text('Save'),
              ),
            )
          else
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_horiz_rounded),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              itemBuilder: (_) => [
                if (widget.idea.state == IdeaState.active)
                  const PopupMenuItem(
                    value: 'archive',
                    child: Row(
                      children: [
                        Icon(Icons.archive_outlined, size: 18),
                        SizedBox(width: 10),
                        Text('Archive'),
                      ],
                    ),
                  )
                else
                  const PopupMenuItem(
                    value: 'restore',
                    child: Row(
                      children: [
                        Icon(Icons.unarchive_outlined, size: 18),
                        SizedBox(width: 10),
                        Text('Restore'),
                      ],
                    ),
                  ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline_rounded,
                          size: 18, color: AppTheme.archiveColor),
                      SizedBox(width: 10),
                      Text('Delete',
                          style: TextStyle(color: AppTheme.archiveColor)),
                    ],
                  ),
                ),
              ],
              onSelected: (val) {
                if (val == 'archive') _archive();
                if (val == 'restore') {
                  widget.store.restoreIdea(widget.idea);
                  Navigator.pop(context);
                }
                if (val == 'delete') _delete();
              },
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // State badge
            if (widget.idea.state == IdeaState.archived)
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.archiveColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.archive_rounded,
                        size: 14, color: AppTheme.archiveColor),
                    const SizedBox(width: 6),
                    Text(
                      'Archived',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.archiveColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

            // Idea text
            _SectionCard(
              child: TextField(
                controller: _textController,
                maxLines: null,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontSize: 20,
                      height: 1.5,
                    ),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  hintText: 'Your idea…',
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Notes section
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 4, bottom: 8),
                  child: Row(
                    children: [
                      const Icon(Icons.notes_rounded,
                          size: 16, color: AppTheme.textSecondary),
                      const SizedBox(width: 6),
                      Text(
                        'Notes',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                              letterSpacing: 0.4,
                            ),
                      ),
                    ],
                  ),
                ),
                _SectionCard(
                  child: TextField(
                    controller: _notesController,
                    maxLines: null,
                    minLines: 3,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontSize: 15,
                          height: 1.65,
                          color: AppTheme.textSecondary,
                        ),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Expand your thought… add context, questions, or next steps.',
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Metadata
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.divider.withOpacity(0.5),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  _MetaRow(
                    icon: Icons.calendar_today_outlined,
                    label: 'Created',
                    value: _formatDateTime(widget.idea.createdAt),
                  ),
                  const Divider(height: 16, color: AppTheme.divider),
                  _MetaRow(
                    icon: Icons.edit_outlined,
                    label: 'Updated',
                    value: _formatDateTime(widget.idea.updatedAt),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  String _formatDateTime(DateTime dt) {
    final months = [
      'Jan','Feb','Mar','Apr','May','Jun',
      'Jul','Aug','Sep','Oct','Nov','Dec'
    ];
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}  $h:$m';
  }
}

class _SectionCard extends StatelessWidget {
  final Widget child;

  const _SectionCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _MetaRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _MetaRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: AppTheme.textHint),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppTheme.textHint,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12,
            color: AppTheme.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
