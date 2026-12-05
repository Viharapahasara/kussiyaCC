import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:kussiya/services/community_service.dart';
import 'package:kussiya/services/media_upload_service.dart';
import 'package:kussiya/theme/theme.dart';
import 'package:kussiya/widget/frosted_app_bar.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key, this.existingPost});

  final CommunityPost? existingPost;

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  static const _quickTags = ['#SriLankan', '#QuickMeal', '#Healthy', '#Dessert', '#Vegetarian'];
  final _titleCtrl = TextEditingController();
  final _prepCtrl = TextEditingController();
  final _stepsCtrl = TextEditingController();
  final _videoCtrl = TextEditingController();
  final _tagCtrl = TextEditingController();
  final List<XFile> _images = [];
  final Set<String> _selectedTags = {};
  String _timeUnit = 'min';
  bool _isPosting = false;

  bool get _isEditing => widget.existingPost != null;

  @override
  void initState() {
    super.initState();
    final p = widget.existingPost;
    if (p != null) {
      _titleCtrl.text = p.title;
      _stepsCtrl.text = p.steps;
      _videoCtrl.text = p.videoUrl;
      _tagCtrl.text = p.hashtags.map((t) => '#$t').join(' ');
      final parts = p.prepTime.split(' ');
      if (parts.isNotEmpty) _prepCtrl.text = parts.first;
      if (parts.length > 1 && ['min', 'hour', 'day'].contains(parts[1])) {
        _timeUnit = parts[1];
      }
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _prepCtrl.dispose();
    _stepsCtrl.dispose();
    _videoCtrl.dispose();
    _tagCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    final picked = await ImagePicker().pickMultiImage(limit: 5);
    if (picked.isEmpty) return;
    setState(() {
      _images.addAll(picked);
      if (_images.length > 5) _images.removeRange(5, _images.length);
    });
  }

  Future<void> _publish() async {
    if (_titleCtrl.text.trim().isEmpty || _isPosting) return;
    if (!_isEditing && _images.isEmpty) return;

    setState(() => _isPosting = true);
    try {
      final prepNum = _prepCtrl.text.trim();
      final prepTime = prepNum.isEmpty ? '' : '$prepNum $_timeUnit';
      final typedTags = _tagCtrl.text.split(RegExp(r'[\s,]+')).where((t) => t.isNotEmpty);
      final allTags = {..._selectedTags, ...typedTags}.toList();

      if (_isEditing) {
        await CommunityService.instance.updatePost(
          widget.existingPost!.id,
          title: _titleCtrl.text,
          prepTime: prepTime,
          steps: _stepsCtrl.text,
          videoUrl: _videoCtrl.text,
          hashtags: allTags,
        );
      } else {
        final urls = await MediaUploadService.instance.uploadPostImages(_images);
        if (urls.isEmpty) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Image upload failed. Check Cloudinary cloudName/preset.')),
          );
          return;
        }
        await CommunityService.instance.createPost(
          title: _titleCtrl.text,
          prepTime: prepTime,
          steps: _stepsCtrl.text,
          videoUrl: _videoCtrl.text,
          imageUrls: urls,
          hashtags: allTags,
        );
      }

      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      debugPrint('Publish error: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Save failed: $e')));
    } finally {
      if (mounted) setState(() => _isPosting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final canSubmit = !_isPosting && (_isEditing || _images.isNotEmpty);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: FrostedAppBar(title: Text(_isEditing ? 'Edit recipe' : 'Publish recipe')),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.pageMargin,
          MediaQuery.paddingOf(context).top + kToolbarHeight + AppSpacing.gutterMd,
          AppSpacing.pageMargin,
          AppSpacing.gutterXl,
        ),
        children: [
          if (!_isEditing) ...[
            FilledButton.icon(
              onPressed: _isPosting ? null : _pickImages,
              style: FilledButton.styleFrom(
                backgroundColor: c.secondaryContainer,
                foregroundColor: c.onSecondaryContainer,
              ),
              icon: const Icon(Icons.add_a_photo_outlined),
              label: Text('Add dish photos (${_images.length}/5)'),
            ),
            if (_images.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.gutterMd),
              SizedBox(
                height: 96,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _images.length,
                  separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.gutterSm),
                  itemBuilder: (_, i) => Stack(
                    children: [
                      ClipRRect(
                        borderRadius: AppRadius.borderMd,
                        child: Image.file(File(_images[i].path), width: 96, height: 96, fit: BoxFit.cover),
                      ),
                      Positioned(
                        top: AppSpacing.gutterXs,
                        right: AppSpacing.gutterXs,
                        child: GestureDetector(
                          onTap: () => setState(() => _images.removeAt(i)),
                          child: CircleAvatar(
                            radius: 12,
                            backgroundColor: c.surface,
                            child: Icon(Icons.close, size: 14, color: c.onSurface),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.gutterMd),
          ],
          Text('Recipe name', style: t.labelMedium?.copyWith(color: c.onSurface)),
          const SizedBox(height: AppSpacing.gutterXs),
          TextField(controller: _titleCtrl, decoration: const InputDecoration(hintText: 'e.g. Pol Roti & Lunumiris')),
          const SizedBox(height: AppSpacing.gutterMd),
          Text('Prep time', style: t.labelMedium?.copyWith(color: c.onSurface)),
          const SizedBox(height: AppSpacing.gutterXs),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _prepCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(hintText: '20'),
                ),
              ),
              const SizedBox(width: AppSpacing.gutterSm),
              SegmentedButton<String>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: 'min', label: Text('min')),
                  ButtonSegment(value: 'hour', label: Text('hour')),
                  ButtonSegment(value: 'day', label: Text('day')),
                ],
                selected: {_timeUnit},
                onSelectionChanged: (s) => setState(() => _timeUnit = s.first),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.gutterMd),
          Text('Cooking steps', style: t.labelMedium?.copyWith(color: c.onSurface)),
          const SizedBox(height: AppSpacing.gutterXs),
          TextField(
            controller: _stepsCtrl,
            minLines: 7,
            maxLines: 14,
            decoration: const InputDecoration(hintText: 'Step-by-step instructions...'),
          ),
          const SizedBox(height: AppSpacing.gutterMd),
          Text('Video link (optional)', style: t.labelMedium?.copyWith(color: c.onSurface)),
          const SizedBox(height: AppSpacing.gutterXs),
          TextField(controller: _videoCtrl, decoration: const InputDecoration(hintText: 'YouTube, Instagram, or TikTok URL')),
          const SizedBox(height: AppSpacing.gutterMd),
          Text('Add hashtags', style: t.labelMedium?.copyWith(color: c.onSurface)),
          const SizedBox(height: AppSpacing.gutterXs),
          TextField(controller: _tagCtrl, decoration: const InputDecoration(hintText: 'e.g. #srilankan #parippu #කෑම')),
          const SizedBox(height: AppSpacing.gutterSm),
          Wrap(
            spacing: AppSpacing.gutterSm,
            children: _quickTags.map((tag) {
              return FilterChip(
                label: Text(tag),
                selected: _selectedTags.contains(tag),
                onSelected: (v) => setState(() => v ? _selectedTags.add(tag) : _selectedTags.remove(tag)),
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.gutterLg),
          FilledButton(
            onPressed: canSubmit ? _publish : null,
            child: Text(
              _isPosting
                  ? (_isEditing ? 'Saving...' : 'Publishing...')
                  : (_isEditing ? 'Save changes' : 'Publish recipe'),
            ),
          ),
        ],
      ),
    );
  }
}