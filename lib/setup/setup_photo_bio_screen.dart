import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:kussiya/data/profile_data.dart';
import 'package:kussiya/setup/profile_setup_controller.dart';
import 'package:kussiya/setup/setup_step_header.dart';
import 'package:kussiya/theme/theme.dart';

class SetupPhotoBioScreen extends StatefulWidget {
  const SetupPhotoBioScreen({super.key, required this.controller});

  final ProfileSetupController controller;

  @override
  State<SetupPhotoBioScreen> createState() => _SetupPhotoBioScreenState();
}

class _SetupPhotoBioScreenState extends State<SetupPhotoBioScreen> {
  late final TextEditingController _bioCtrl;
  bool _isPicking = false;

  @override
  void initState() {
    super.initState();
    _bioCtrl = TextEditingController(text: widget.controller.data.bio);
  }

  @override
  void dispose() {
    _bioCtrl.dispose();
    super.dispose();
  }

  void _showMessage(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _pickPhoto() async {
    if (_isPicking) return;
    setState(() => _isPicking = true);

    try {
      final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (picked == null) return;

      // Original image එක 10 MB ට වඩා වැඩි නම් නවත්වනවා
      final originalSize = await picked.length();
      const maxOriginalBytes = 10 * 1024 * 1024;
      if (originalSize > maxOriginalBytes) {
        _showMessage('Please choose an image smaller than 10 MB.');
        return;
      }

      // 400x400 WebP විදියට compress කරනවා (~20–60 KB)
      final compressed = await FlutterImageCompress.compressWithFile(
        picked.path,
        minWidth: 400,
        minHeight: 400,
        quality: 70,
        format: CompressFormat.webp,
      );
      if (compressed == null) {
        _showMessage('Could not process this image.');
        return;
      }

      // Firestore 1 MB document limit එකට safe වෙන්න compressed size එක max 700 KB
      const maxCompressedBytes = 700 * 1024;
      if (compressed.length > maxCompressedBytes) {
        _showMessage('Compressed image is still too large. Try another photo.');
        return;
      }

      setState(() {
        widget.controller.data.photoUrl = 'data:image/webp;base64,${base64Encode(compressed)}';
      });
    } finally {
      if (mounted) setState(() => _isPicking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final photoUrl = widget.controller.data.photoUrl;

    return Stack(
      fit: StackFit.expand,
      children: [
        Image.network(
          'https://images.pexels.com/photos/38331255/pexels-photo-38331255.jpeg?auto=compress&cs=tinysrgb&w=720',
          fit: BoxFit.cover,
        ),
        ColoredBox(color: c.surface.withValues(alpha: 0.5)),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.pageMargin),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SetupStepHeader(
                  step: 3,
                  onBack: widget.controller.previousStep,
                  onSkip: widget.controller.nextStep,
                ),
                const SizedBox(height: AppSpacing.gutterLg),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('Add a photo & bio', style: AppTextStyles.headlineLgMobile.copyWith(color: c.onSurface)),
                        const SizedBox(height: AppSpacing.gutterXs),
                        Text(
                          'Upload a profile photo and write a short About me so fellow home cooks know you.',
                          style: t.bodyMedium?.copyWith(color: c.onSurfaceVariant),
                        ),
                        const SizedBox(height: AppSpacing.gutterLg),
                        Card(
                          color: c.background.withValues(alpha: 0.5),
                        /*  shape: RoundedRectangleBorder(
                            side: BorderSide.none
                          ),*/
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.gutterMd),
                            child: Column(
                              children: [
                                CircleAvatar(
                                  radius: AppSpacing.gutterXl,
                                  backgroundColor: c.surfaceContainerLow,
                                  backgroundImage: ProfileData.imageFrom(photoUrl),
                                  child: photoUrl == null ? Icon(Icons.person_outline, color: c.primary) : null,
                                ),
                                const SizedBox(height: AppSpacing.gutterMd),
                                ActionChip(
                                  avatar: _isPicking
                                      ? SizedBox.square(
                                          dimension: AppSpacing.gutterMd,
                                          child: CircularProgressIndicator(strokeWidth: 2, color: c.primary),
                                        )
                                      : const Icon(Icons.upload),
                                  label: Text(_isPicking ? 'Processing...' : 'Upload photo'),
                                  onPressed: _isPicking ? null : _pickPhoto,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.gutterLg),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('About me', style: t.labelMedium?.copyWith(color: c.onSurface)),
                            Text('${_bioCtrl.text.length}/160', style: AppTextStyles.monoSm.copyWith(color: c.onSurfaceVariant)),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.gutterXs),
                        TextField(
                          controller: _bioCtrl,
                          maxLines: 3,
                          maxLength: 160,
                          decoration: InputDecoration(
                            hintText: 'Tell others what you love to cook...',
                            counterText: '',
                            fillColor: c.surfaceContainerLowest.withValues(alpha: 0.6)
                          ),
                          onChanged: (v) => setState(() => widget.controller.data.bio = v),
                        ),
                      ],
                    ),
                  ),
                ),
             //   const Spacer(),
                FilledButton(
                  onPressed: _isPicking
                      ? null
                      : () {
                          widget.controller.data.bio = _bioCtrl.text.trim();
                          widget.controller.nextStep();
                        },
                  child: const Text('Continue'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}