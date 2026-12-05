import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:kussiya/data/profile_data.dart';
import 'package:kussiya/pages/community/post_detail_screen.dart';
import 'package:kussiya/services/community_service.dart';
import 'package:kussiya/theme/theme.dart';
import 'package:kussiya/widget/community_widget/comments_sheet.dart';

import 'package:kussiya/widget/frosted_app_bar.dart';
import 'package:kussiya/widget/post_card.dart';
import 'package:kussiya/widget/profile_widget/profile_hero_card.dart';
import 'package:provider/provider.dart';

class UserPostsScreen extends StatefulWidget {
  const UserPostsScreen({super.key, required this.userId, required this.userName});

  final String userId;
  final String userName;

  @override
  State<UserPostsScreen> createState() => _UserPostsScreenState();
}

class _UserPostsScreenState extends State<UserPostsScreen> {
  List<CommunityPost> _posts = [];
  ProfileData? _userProfile;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final posts = await CommunityService.instance.fetchUserPosts(widget.userId);
      if (mounted) setState(() => _posts = posts);
    } catch (e) {
      debugPrint('UserPosts error: $e');
    }

    try {
      final userDoc = await FirebaseFirestore.instance.collection('users').doc(widget.userId).get();
      final map = userDoc.data();
      if (mounted && map != null) {
        setState(() => _userProfile = ProfileData.fromMap(map));
      }
    } catch (e) {
      debugPrint('UserProfile error: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final likedIds = context.watch<CommunityService>().likedPostIds;

    final totalLikes = _posts.fold<int>(0, (sum, p) => sum + p.likesCount);
    final totalComments = _posts.fold<int>(0, (sum, p) => sum + p.commentsCount);
    final displayName = (_userProfile?.fullName.isNotEmpty == true)
        ? _userProfile!.fullName
        : widget.userName;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: FrostedAppBar(title: Text(displayName)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: EdgeInsets.zero,
              children: [
                ProfileHeroCard(
                  name: displayName,
                  email: '',
                  profile: _userProfile,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.pageMargin,
                    AppSpacing.gutterMd,
                    AppSpacing.pageMargin,
                    AppSpacing.gutterXl,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Card(
                        shape: RoundedRectangleBorder(borderRadius: AppRadius.borderLg, side: BorderSide.none),
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.gutterMd),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _StatColumn(label: 'Posts', value: '${_posts.length}'),
                              _StatColumn(label: 'Total likes', value: '$totalLikes'),
                              _StatColumn(label: 'Comments', value: '$totalComments'),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.gutterMd),
                      if (_posts.isEmpty)
                        Center(child: Text('No posts yet.', style: t.bodyMedium?.copyWith(color: c.onSurfaceVariant)))
                      else
                        ..._posts.map((post) => PostCard(
                              post: post,
                              isLiked: likedIds.contains(post.id),
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(builder: (_) => PostDetailScreen(post: post)),
                              ),
                              onLike: () => context.read<CommunityService>().toggleLike(post.id),
                              onComment: () => showModalBottomSheet<void>(
                                context: context,
                                isScrollControlled: true,
                                builder: (_) => CommentsSheet(postId: post.id),
                              ),
                              onAuthorTap: () {},
                            )),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  const _StatColumn({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    return Column(
      children: [
        Text(value, style: AppTextStyles.headlineMd.copyWith(color: c.onSurface)),
        Text(label, style: t.bodySmall?.copyWith(color: c.onSurfaceVariant)),
      ],
    );
  }
}