import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:kussiya/data/profile_data.dart';
import 'package:kussiya/services/profile_service.dart';
import 'package:kussiya/theme/theme.dart';
import 'package:provider/provider.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  static const _platforms = ['Instagram', 'YouTube', 'TikTok', 'Facebook'];

  late final TextEditingController _nameCtrl;
  late final TextEditingController _usernameCtrl;
  late final TextEditingController _bioCtrl;
  late List<({String platform, TextEditingController url})> _socialRows;
  String? _photoUrl;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final p = context.read<ProfileService>().profile;
    _nameCtrl = TextEditingController(text: p?.fullName ?? '');
    _usernameCtrl = TextEditingController(text: p?.username ?? '');
    _bioCtrl = TextEditingController(text: p?.bio ?? '');
    _photoUrl = p?.photoUrl;
    _socialRows = (p?.socialLinks.entries.toList() ?? [])
        .map((e) => (platform: e.key, url: TextEditingController(text: e.value)))
        .toList();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _usernameCtrl.dispose();
    _bioCtrl.dispose();
    for (final row in _socialRows) {
      row.url.dispose();
    }
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked == null) return;
    final compressed = await FlutterImageCompress.compressWithFile(
      picked.path,
      minWidth: 400,
      minHeight: 400,
      quality: 70,
      format: CompressFormat.webp,
    );
    if (compressed == null || compressed.length > 700 * 1024) return;
    setState(() => _photoUrl = 'data:image/webp;base64,${base64Encode(compressed)}');
  }

  Future<void> _save() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      final parts = _nameCtrl.text.trim().split(RegExp(r'\s+'));
      final links = {
        for (final r in _socialRows)
          if (r.url.text.trim().isNotEmpty) r.platform: r.url.text.trim(),
      };
      final current = context.read<ProfileService>().profile ?? ProfileData();
      final updated = current.copyWith(
        firstName: parts.isNotEmpty ? parts.first : '',
        lastName: parts.length > 1 ? parts.sublist(1).join(' ') : '',
        username: _usernameCtrl.text.trim().replaceFirst('@', ''),
        bio: _bioCtrl.text.trim(),
        photoUrl: _photoUrl,
        socialLinks: links,
      );
      await context.read<ProfileService>().saveProfile(updated);
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final email = FirebaseAuth.instance.currentUser?.email ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit profile'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.pageMargin),
            child: FilledButton(
              onPressed: _isSaving ? null : _save,
              child: const Text('Save'),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.pageMargin),
        children: [
          Center(
            child: GestureDetector(
              onTap: _pickPhoto,
              child: Column(
                children: [
                  CircleAvatar(
                    radius: AppSpacing.gutterXl,
                    backgroundColor: c.surfaceContainerLow,
                    backgroundImage: ProfileData.imageFrom(_photoUrl),
                    child: _photoUrl == null ? Icon(Icons.person_outline, color: c.primary) : null,
                  ),
                  const SizedBox(height: AppSpacing.gutterSm),
                  Text('Change photo', style: t.labelSmall?.copyWith(color: c.primary)),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.gutterLg),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.gutterMd),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Name', style: t.labelMedium?.copyWith(color: c.onSurface)),
                  const SizedBox(height: AppSpacing.gutterXs),
                  TextField(controller: _nameCtrl, textCapitalization: TextCapitalization.words),
                  const SizedBox(height: AppSpacing.gutterMd),
                  Text('Username', style: t.labelMedium?.copyWith(color: c.onSurface)),
                  const SizedBox(height: AppSpacing.gutterXs),
                  TextField(controller: _usernameCtrl, decoration: const InputDecoration(prefixText: '@')),
                  const SizedBox(height: AppSpacing.gutterMd),
                  Text('Email', style: t.labelMedium?.copyWith(color: c.onSurface)),
                  const SizedBox(height: AppSpacing.gutterXs),
                  TextField(controller: TextEditingController(text: email), enabled: false),
                  const SizedBox(height: AppSpacing.gutterMd),
                  Text('About me', style: t.labelMedium?.copyWith(color: c.onSurface)),
                  const SizedBox(height: AppSpacing.gutterXs),
                  TextField(controller: _bioCtrl, maxLines: 3, maxLength: 160),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.gutterMd),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.gutterMd),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Social media links', style: t.labelMedium?.copyWith(color: c.onSurface)),
                      TextButton(
                        onPressed: () => setState(() {
                          _socialRows.add((platform: 'Instagram', url: TextEditingController()));
                        }),
                        child: const Text('+ Add link'),
                      ),
                    ],
                  ),
                  ...List.generate(_socialRows.length, (i) {
                    final row = _socialRows[i];
                    return Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.gutterSm),
                      child: Row(
                        children: [
                          DropdownButton<String>(
                            value: row.platform,
                            items: _platforms.map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
                            onChanged: (v) {
                              if (v == null) return;
                              setState(() => _socialRows[i] = (platform: v, url: row.url));
                            },
                          ),
                          const SizedBox(width: AppSpacing.gutterSm),
                          Expanded(
                            child: TextField(
                              controller: row.url,
                              decoration: const InputDecoration(hintText: 'https://...'),
                            ),
                          ),
                          IconButton(
                            onPressed: () => setState(() => _socialRows.removeAt(i)),
                            icon: Icon(Icons.close, color: c.onSurfaceVariant),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}