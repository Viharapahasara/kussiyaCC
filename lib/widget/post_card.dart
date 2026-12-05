import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:kussiya/services/community_service.dart';
import 'package:kussiya/theme/theme.dart';

class PostCard extends StatefulWidget {
  const PostCard({
    super.key,
    required this.post,
    required this.isLiked,
    required this.onLike,
    required this.onComment,
    required this.onAuthorTap, this.onTap,
  });

  final CommunityPost post;
  final bool isLiked;
  final VoidCallback onLike;
  final VoidCallback onComment;
  final VoidCallback onAuthorTap;
  final VoidCallback? onTap;

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  int _photoIndex = 0;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final p = widget.post;

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(bottom: AppSpacing.gutterMd),
      shape: RoundedRectangleBorder(borderRadius: AppRadius.borderLg, side: BorderSide.none),
      child: InkWell(
        onTap: widget.onTap,
        child: AspectRatio(
          aspectRatio: 5 / 4,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // 1. Photos PageView (Max 5)
              PageView.builder(
                itemCount: p.imageUrls.length,
                onPageChanged: (i) => setState(() => _photoIndex = i),
                itemBuilder: (_, i) => Image.network(p.imageUrls[i], fit: BoxFit.cover),
              ),
        
              // 2. Smooth upward blur + gradient scrim (CookTodayCard style)
              IgnorePointer(
                child: ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback: (rect) => LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.15, 0.55, 1.0],
                    colors: [c.surface.withValues(alpha: 0.0), c.surface.withValues(alpha: 0.85), c.surface],
                  ).createShader(rect),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: const [0.15, 0.55, 1.0],
                          colors: [
                            c.surface.withValues(alpha: 0.0),
                            c.surface.withValues(alpha: 0.72),
                            c.surface.withValues(alpha: 0.96),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
        
              // 3. Top-right photo counter (1/5)
              if (p.imageUrls.length > 1)
                Positioned(
                  top: AppSpacing.gutterSm,
                  right: AppSpacing.gutterSm,
                  child: Chip(
                    label: Text('${_photoIndex + 1}/${p.imageUrls.length}', style: AppTextStyles.monoSm.copyWith(color: c.onSurface)),
                  ),
                ),
        
              // 4. Bottom details + Like & Comment
              Positioned(
                left: AppSpacing.gutterMd,
                right: AppSpacing.gutterMd,
                bottom: AppSpacing.gutterMd,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: widget.onAuthorTap,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(p.title, style: t.titleLarge?.copyWith(color: c.onSurface)),
                            const SizedBox(height: AppSpacing.gutterXs),
                            Text(
                              'by @${p.authorUsername.isNotEmpty ? p.authorUsername : p.authorName}'
                              '${p.prepTime.isNotEmpty ? ' · ${p.prepTime}' : ''}',
                              style: t.bodySmall?.copyWith(color: c.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                    ),
                    ActionChip(
                      avatar: Icon(
                        widget.isLiked ? Icons.favorite : Icons.favorite_border,
                        color: widget.isLiked ? c.error : c.onSurfaceVariant,
                      ),
                      label: Text('${p.likesCount}', style: AppTextStyles.monoSm.copyWith(color: c.onSurface)),
                      onPressed: widget.onLike,
                    ),
                    const SizedBox(width: AppSpacing.gutterXs),
                    ActionChip(
                      avatar: Icon(Icons.chat_bubble_outline, color: c.onSurfaceVariant),
                      label: Text('${p.commentsCount}', style: AppTextStyles.monoSm.copyWith(color: c.onSurface)),
                      onPressed: widget.onComment,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}