import 'package:flutter/material.dart';
import 'package:kussiya/data/profile_data.dart';
import 'package:kussiya/setup/profile_setup_controller.dart';
import 'package:kussiya/setup/setup_finish_screen.dart';
import 'package:kussiya/setup/setup_name_screen.dart';
import 'package:kussiya/setup/setup_photo_bio_screen.dart';
import 'package:kussiya/setup/setup_username_screen.dart';
import 'package:kussiya/setup/setup_welcome_screen.dart';
import 'package:kussiya/theme/theme.dart';

/// Welcome + Steps 1–4 ඔක්කොම manage කරන main setup flow widget එක
class SetupFlow extends StatefulWidget {
  const SetupFlow({super.key, required this.onCompleted});

  final void Function(ProfileData data) onCompleted;

  @override
  State<SetupFlow> createState() => _SetupFlowState();
}

class _SetupFlowState extends State<SetupFlow> {
  final _controller = ProfileSetupController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _complete({bool skipped = false}) async {
  try {
    await _controller.saveProfile(skipped: skipped);
    if (mounted) widget.onCompleted(_controller.data);
  } catch (e) {
    print('Error saving profile: $e');
    debugPrint('Firestore save error: $e');
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Save failed: $e')),
    );
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.pageMargin),
          child: ListenableBuilder(
            listenable: _controller,
            builder: (context, _) {
              return switch (_controller.currentStep) {
                0 => SetupWelcomeScreen(
                    onStart: () => _controller.goToStep(1),
                    onSkip: () => _complete(skipped: true),
                  ),
                1 => SetupNameScreen(controller: _controller),
                2 => SetupUsernameScreen(controller: _controller),
                3 => SetupPhotoBioScreen(controller: _controller),
                _ => SetupFinishScreen(
                    controller: _controller,
                    onFinish: () => _complete(),
                  ),
              };
            },
          ),
        ),
      ),
    );
  }
}