import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:kussiya/data/profile_data.dart';
import 'package:kussiya/services/community_service.dart';
import 'package:kussiya/theme/theme.dart';

class CommentsSheet extends StatefulWidget {
  const CommentsSheet({super.key, required this.postId});
  final String postId;

  @override
  State<CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<CommentsSheet> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_ctrl.text.trim().isEmpty) return;
    final text = _ctrl.text;
    _ctrl.clear();
    await CommunityService.instance.addComment(widget.postId, text);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.65,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.gutterMd),
              child: Text('Comments', style: t.titleLarge?.copyWith(color: c.onSurface)),
            ),
            const Divider(height: 1),
            Expanded(
             child: StreamBuilder<QuerySnapshot>(
                stream: CommunityService.instance.commentsStream(widget.postId),
                builder: (context, snap) {
                  final docs = snap.data?.docs ?? [];
                  if (docs.isEmpty) {
                    return Center(child: Text('No comments yet.', style: t.bodyMedium?.copyWith(color: c.onSurfaceVariant)));
                  }
                  return ListView.builder(
                    itemCount: docs.length,
                    itemBuilder: (_, i) {
                     final d = (docs[i].data() as Map<String, dynamic>?) ?? {};
                      final photo = d['userPhotoUrl'] as String?;
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundImage: ProfileData.imageFrom(photo),
                          child: photo == null ? const Icon(Icons.person_outline) : null,
                        ),
                        title: Text((d['userName'] ?? 'Chef') as String, style: t.labelLarge?.copyWith(color: c.onSurface)),
                        subtitle: Text((d['text'] ?? '') as String, style: t.bodyMedium?.copyWith(color: c.onSurface)),
                      );
                    },
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.pageMargin),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      onSubmitted: (_) => _send(),
                      decoration: const InputDecoration(hintText: 'Write a comment...'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.gutterSm),
                  IconButton.filled(onPressed: _send, icon: const Icon(Icons.send)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}