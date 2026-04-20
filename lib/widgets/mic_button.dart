import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/voicebot_provider.dart';
import 'waveform_animation.dart';

class MicButton extends ConsumerStatefulWidget {
  const MicButton({super.key});

  @override
  ConsumerState<MicButton> createState() => _MicButtonState();
}

class _MicButtonState extends ConsumerState<MicButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(voicebotProvider);

    return GestureDetector(
      onLongPressStart: (_) {
        setState(() => _isPressed = true);
        ref.read(voicebotProvider.notifier).startRecording();
      },
      onLongPressEnd: (_) {
        setState(() => _isPressed = false);
        ref.read(voicebotProvider.notifier).stopRecording();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          color: _getButtonColor(state),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: _isPressed && state == VoicebotState.recording
              ? const WaveformAnimation()
              : Icon(
                  _getButtonIcon(state),
                  color: Colors.white,
                  size: 32,
                ),
        ),
      ),
    );
  }

  Color _getButtonColor(VoicebotState state) {
    switch (state) {
      case VoicebotState.recording:
        return Colors.red;
      case VoicebotState.thinking:
        return Colors.orange;
      case VoicebotState.speaking:
        return Colors.green;
      default:
        return Theme.of(context).colorScheme.primary;
    }
  }

  IconData _getButtonIcon(VoicebotState state) {
    switch (state) {
      case VoicebotState.recording:
        return Icons.mic;
      case VoicebotState.thinking:
        return Icons.hourglass_empty;
      case VoicebotState.speaking:
        return Icons.volume_up;
      default:
        return Icons.mic_none;
    }
  }
}
