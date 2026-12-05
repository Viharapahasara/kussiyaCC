import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:kussiya/pages/community/create_post_screen.dart';
import 'package:kussiya/pages/community/post_detail_screen.dart';
import 'package:kussiya/pages/community/user_posts_screen.dart';

import 'package:kussiya/services/community_service.dart';
import 'package:kussiya/theme/theme.dart';
import 'package:kussiya/widget/community_widget/comments_sheet.dart';

import 'package:kussiya/widget/kussiya_app_bar.dart';
import 'package:kussiya/widget/post_card.dart';
import 'package:provider/provider.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key, required this.onSignOut});

  final VoidCallback onSignOut;

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  final _scrollCtrl = ScrollController();
  final _searchCtrl = TextEditingController();
  List<CommunityPost> _posts = [];
  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    CommunityService.instance.loadLikedPosts();
    _refresh();
    _scrollCtrl.addListener(() {
      if (_scrollCtrl.position.pixels >=
          _scrollCtrl.position.maxScrollExtent - 200) {
        _loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    setState(() => _loading = true);
    final list = _searchCtrl.text.trim().isEmpty
        ? await CommunityService.instance.fetchExplorePosts()
        : await CommunityService.instance.searchPosts(_searchCtrl.text);
    if (mounted) {
      setState(() {
        _posts = list;
        _hasMore = list.length >= 10;
        _loading = false;
      });
    }
  }

  Future<void> _loadMore() async {
    if (_loadingMore ||
        !_hasMore ||
        _posts.isEmpty ||
        _searchCtrl.text.trim().isNotEmpty)
      return;
    setState(() => _loadingMore = true);
    final more = await CommunityService.instance.fetchExplorePosts(
      lastDoc: _posts.last.rawDoc,
    );
    if (mounted) {
      setState(() {
        _posts.addAll(more);
        _hasMore = more.length >= 10;
        _loadingMore = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final likedIds = context.watch<CommunityService>().likedPostIds;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: KussiyaAppBar(onSignOut: widget.onSignOut),
      floatingActionButton: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.paddingOf(context).bottom,// + kBottomNavigationBarHeight,// + AppSpacing.gutterLg,
        ),
        child: FloatingActionButton(
          onPressed: () async {
            final posted = await Navigator.of(context).push<bool>(
              MaterialPageRoute(builder: (_) => const CreatePostScreen()),
            );
            if (posted == true) _refresh();
          },
          child: const Icon(Icons.add),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          controller: _scrollCtrl,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            AppSpacing.pageMargin,
            MediaQuery.paddingOf(context).top +
                kToolbarHeight +
                AppSpacing.gutterMd,
            AppSpacing.pageMargin,
            kBottomNavigationBarHeight + AppSpacing.gutterXl * 2,
          ),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Community',
                  style: AppTextStyles.headlineLgMobile.copyWith(
                    color: c.onSurface,
                  ),
                ),
                ActionChip(
                  avatar: const Icon(Icons.person_outline),
                  label: const Text('My recipes'),
                  onPressed: () {
                    final uid = FirebaseAuth.instance.currentUser?.uid;
                    if (uid == null) return;
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => UserPostsScreen(
                          userId: uid,
                          userName: 'My recipes',
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.gutterMd),
            SearchBar(
              controller: _searchCtrl,
              hintText: 'Search recipes or #hashtags...',
              leading: const Icon(Icons.search),
              onSubmitted: (_) => _refresh(),
            ),
            const SizedBox(height: AppSpacing.gutterMd),
            if (_loading)
              const Center(child: CircularProgressIndicator())
            else if (_posts.isEmpty)
              Center(
                child: Text(
                  'No posts yet.',
                  style: context.text.bodyMedium?.copyWith(
                    color: c.onSurfaceVariant,
                  ),
                ),
              )
            else
              ..._posts.map(
                (post) => PostCard(
                  post: post,
                  isLiked: likedIds.contains(post.id),
                  onLike: () =>
                      context.read<CommunityService>().toggleLike(post.id),
                  onComment: () => showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => CommentsSheet(postId: post.id),
                  ),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => PostDetailScreen(post: post),
                    ),
                  ),
                  onAuthorTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => UserPostsScreen(
                        userId: post.authorId,
                        userName: post.authorName,
                      ),
                    ),
                  ),
                ),
              ),
            if (_loadingMore) const Center(child: CircularProgressIndicator()),
          ],
        ),
      ),
    );
  }
}
