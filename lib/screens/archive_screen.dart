// lib/screens/archive_screen.dart

import 'package:flutter/material.dart';
import '../models/idea.dart';
import '../providers/idea_store.dart';
import '../theme.dart';
import 'detail_screen.dart';

class ArchiveScreen extends StatelessWidget {
  final IdeaStore store;

  const ArchiveScreen({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (_, __) {
        final archived = store.archivedIdeas;

        return Scaffold(
          backgroundColor: AppTheme.bg,
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: Row(
              children: [
                const Text('Archive'),
                const SizedBox(width: 8),
                if (archived.isNotEmpty)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppTheme.accentLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${archived.length}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.accent,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          body: archived.isEmpty
              ? _EmptyArchive()
              : ListView.separated(
                  padding: const EdgeInsets.all(20),
                  itemCount: archived.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final idea = archived[i];
                    return _ArchiveItem(
                      idea: idea,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              DetailScreen(idea: idea, store: store),
                        ),
                      ),
                      onRestore: () {
                        store.restoreIdea(idea);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text('Idea restored to active pool'),
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      },
                    );
                  },
                ),
        );
      },
    );
  }
}

class _ArchiveItem extends StatelessWidget {
  final Idea idea;
  final VoidCallback onTap;
  final VoidCallback onRestore;

  const _ArchiveItem({
    required this.idea,
    required this.onTap,
    required this.onRestore,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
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
        child: Row(
          children: [
            Container(
              width: 4,
              height: 40,
              decoration: BoxDecoration(
                color: AppTheme.archiveColor.withOpacity(0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    idea.text,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontSize: 15,
                          height: 1.4,
                        ),
                  ),
                  if (idea.notes.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      idea.notes,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textHint,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: onRestore,
              icon: const Icon(Icons.unarchive_rounded),
              iconSize: 20,
              color: AppTheme.accent,
              tooltip: 'Restore',
              style: IconButton.styleFrom(
                backgroundColor: AppTheme.accentLight,
                minimumSize: const Size(36, 36),
                padding: EdgeInsets.zero,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyArchive extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppTheme.divider,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.archive_outlined,
              color: AppTheme.textHint,
              size: 32,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Archive is empty',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontSize: 18,
                ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Swipe up on an idea to archive it.',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
          ),
        ],
      ),
    );
  }
}
