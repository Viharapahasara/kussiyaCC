import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:kussiya/data/profile_data.dart';
import 'package:kussiya/pages/community/create_post_screen.dart';
import 'package:kussiya/pages/community/user_posts_screen.dart';
import 'package:kussiya/services/community_service.dart';
import 'package:kussiya/theme/theme.dart';
import 'package:kussiya/widget/frosted_app_bar.dart';
import 'package:provider/provider.dart';

class PostDetailScreen extends StatefulWidget {
  const PostDetailScreen({super.key, required this.post});

  final CommunityPost post;

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  final _commentCtrl = TextEditingController();
  int _photoIndex = 0;
  late int _likesCount;
  late int _commentsCount;

  @override
  void initState() {
    super.initState();
    _likesCount = widget.post.likesCount;
    _commentsCount = widget.post.commentsCount;
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _toggleLike(bool currentlyLiked) async {
    setState(() => _likesCount += currentlyLiked ? -1 : 1);
    await context.read<CommunityService>().toggleLike(widget.post.id);
  }

  Future<void> _sendComment() async {
    final text = _commentCtrl.text.trim();
    if (text.isEmpty) return;
    _commentCtrl.clear();
    setState(() => _commentsCount++);
    await context.read<CommunityService>().addComment(widget.post.id, text);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final p = widget.post;
    final isLiked = context.watch<CommunityService>().likedPostIds.contains(p.id);
    final isOwner = p.authorId == FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: FrostedAppBar(
        title: Text(p.title),
        actions: [
          if (isOwner)
            PopupMenuButton<String>(
              onSelected: (val) async {
                if (val == 'edit') {
                  final updated = await Navigator.of(context).push<bool>(
                    MaterialPageRoute(builder: (_) => CreatePostScreen(existingPost: p)),
                  );
                  if (updated == true && context.mounted) Navigator.pop(context, true);
                } else if (val == 'delete') {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Delete recipe?'),
                      content: const Text('This post will be permanently removed.'),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
                      ],
                    ),
                  );
                  if (ok == true && context.mounted) {
                    await context.read<CommunityService>().deletePost(p.id);
                    if (context.mounted) Navigator.pop(context, true);
                  }
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'edit', child: Text('Edit')),
                PopupMenuItem(value: 'delete', child: Text('Delete')),
              ],
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.pageMargin,
                MediaQuery.paddingOf(context).top + kToolbarHeight + AppSpacing.gutterSm,
                AppSpacing.pageMargin,
                AppSpacing.gutterMd,
              ),
              children: [
                // 1. Photos PageView
                if (p.imageUrls.isNotEmpty)
                  ClipRRect(
                    borderRadius: AppRadius.borderLg,
                    child: AspectRatio(
                      aspectRatio: 4 / 3,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          PageView.builder(
                            itemCount: p.imageUrls.length,
                            onPageChanged: (i) => setState(() => _photoIndex = i),
                            itemBuilder: (_, i) => Image.network(p.imageUrls[i], fit: BoxFit.cover),
                          ),
                          if (p.imageUrls.length > 1)
                            Positioned(
                              top: AppSpacing.gutterSm,
                              right: AppSpacing.gutterSm,
                              child: Chip(
                                label: Text(
                                  '${_photoIndex + 1}/${p.imageUrls.length}',
                                  style: AppTextStyles.monoSm.copyWith(color: c.onSurface),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: AppSpacing.gutterMd),

                // 2. Title + Author + Like/Comment Bar
                Text(p.title, style: AppTextStyles.headlineLgMobile.copyWith(color: c.onSurface)),
                const SizedBox(height: AppSpacing.gutterXs),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => UserPostsScreen(userId: p.authorId, userName: p.authorName),
                          ),
                        ),
                        child: Text(
                          'by @${p.authorUsername.isNotEmpty ? p.authorUsername : p.authorName}'
                          '${p.prepTime.isNotEmpty ? ' · ${p.prepTime}' : ''}',
                          style: t.labelMedium?.copyWith(color: c.primary),
                        ),
                      ),
                    ),
                    ActionChip(
                      avatar: Icon(
                        isLiked ? Icons.favorite : Icons.favorite_border,
                        color: isLiked ? c.error : c.onSurfaceVariant,
                      ),
                      label: Text('$_likesCount', style: AppTextStyles.monoSm.copyWith(color: c.onSurface)),
                      onPressed: () => _toggleLike(isLiked),
                    ),
                    const SizedBox(width: AppSpacing.gutterXs),
                    Chip(
                      avatar: Icon(Icons.chat_bubble_outline, color: c.onSurfaceVariant),
                      label: Text('$_commentsCount', style: AppTextStyles.monoSm.copyWith(color: c.onSurface)),
                    ),
                  ],
                ),

                // 3. Hashtags & Category
                if (p.hashtags.isNotEmpty || p.category.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.gutterSm),
                  Wrap(
                    spacing: AppSpacing.gutterXs,
                    runSpacing: AppSpacing.gutterXs,
                    children: [
                      if (p.category.isNotEmpty) Chip(label: Text(p.category)),
                      ...p.hashtags.map((tag) => Chip(label: Text('#$tag'))),
                    ],
                  ),
                ],

                // 4. Cooking Steps
                if (p.steps.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.gutterMd),
                  Card(
                    shape: RoundedRectangleBorder(borderRadius: AppRadius.borderLg, side: BorderSide.none),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.gutterMd),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Cooking steps', style: t.titleMedium?.copyWith(color: c.onSurface)),
                          const SizedBox(height: AppSpacing.gutterSm),
                          Text(p.steps, style: t.bodyMedium?.copyWith(color: c.onSurface)),
                        ],
                      ),
                    ),
                  ),
                ],

                // 5. Video Link
                if (p.videoUrl.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.gutterMd),
                  Card(
                    shape: RoundedRectangleBorder(borderRadius: AppRadius.borderLg, side: BorderSide.none),
                    child: ListTile(
                      leading: Icon(Icons.play_circle_outline, color: c.primary),
                      title: Text('Video link', style: t.labelLarge?.copyWith(color: c.onSurface)),
                      subtitle: Text(p.videoUrl, style: t.bodySmall?.copyWith(color: c.onSurfaceVariant)),
                    ),
                  ),
                ],

                // 6. Live Comments Section
                const SizedBox(height: AppSpacing.gutterLg),
                Text('Comments', style: t.titleMedium?.copyWith(color: c.onSurface)),
                const SizedBox(height: AppSpacing.gutterSm),
                StreamBuilder<QuerySnapshot>(
                  stream: CommunityService.instance.commentsStream(p.id),
                  builder: (context, snap) {
                    final docs = snap.data?.docs ?? [];
                    if (docs.isEmpty) {
                      return Text('No comments yet. Be the first!', style: t.bodySmall?.copyWith(color: c.onSurfaceVariant));
                    }
                    return Column(
                      children: docs.map((doc) {
                        final d = (doc.data() as Map<String, dynamic>?) ?? {};
                        final photo = d['userPhotoUrl'] as String?;
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundImage: ProfileData.imageFrom(photo),
                            child: photo == null ? const Icon(Icons.person_outline) : null,
                          ),
                          title: Text((d['userName'] ?? 'Chef') as String, style: t.labelLarge?.copyWith(color: c.onSurface)),
                          subtitle: Text((d['text'] ?? '') as String, style: t.bodyMedium?.copyWith(color: c.onSurface)),
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
            ),
          ),

          // Comment input box at bottom
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.pageMargin),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _commentCtrl,
                      onSubmitted: (_) => _sendComment(),
                      decoration: const InputDecoration(hintText: 'Write a comment...'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.gutterSm),
                  IconButton.filled(onPressed: _sendComment, icon: const Icon(Icons.send)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}