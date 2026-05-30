import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';

class VoiceRecordButton extends StatefulWidget {
  final ValueChanged<String> onTranscriptChanged;
  final VoidCallback? onStart;
  final VoidCallback? onStop;

  const VoiceRecordButton({
    super.key,
    required this.onTranscriptChanged,
    this.onStart,
    this.onStop,
  });

  @override
  State<VoiceRecordButton> createState() => _VoiceRecordButtonState();
}

class _VoiceRecordButtonState extends State<VoiceRecordButton> {
  final SpeechToText _speech = SpeechToText();

  bool _isInitializing = false;
  bool _isAvailable = false;
  bool _isListening = false;
  String? _error;

  Future<void> _initIfNeeded() async {
    if (_isAvailable) return;

    setState(() {
      _isInitializing = true;
      _error = null;
    });

    try {
      final available = await _speech.initialize(
        onStatus: (status) {
          if (status == 'done' || status == 'notListening') {
            if (mounted) setState(() => _isListening = false);
            widget.onStop?.call();
          }
        },
        onError: (error) {
          if (!mounted) return;
          setState(() {
            _error = error.errorMsg;
            _isListening = false;
          });
          widget.onStop?.call();
        },
      );

      if (!mounted) return;
      setState(() {
        _isAvailable = available;
        _isInitializing = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _isInitializing = false;
      });
    }
  }

  Future<void> _toggle() async {
    if (_isListening) {
      await _speech.stop();
      if (mounted) setState(() => _isListening = false);
      widget.onStop?.call();
      return;
    }

    await _initIfNeeded();

    if (!_isAvailable) {
      setState(() {
        _error = 'Thiết bị chưa cấp quyền hoặc không hỗ trợ nhận diện giọng nói.';
      });
      return;
    }

    setState(() {
      _error = null;
      _isListening = true;
    });
    widget.onStart?.call();

    await _speech.listen(
      localeId: 'vi_VN',
      listenMode: ListenMode.dictation,
      partialResults: true,
      onResult: (result) {
        widget.onTranscriptChanged(result.recognizedWords);
      },
    );
  }

  @override
  void dispose() {
    _speech.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlinedButton.icon(
          onPressed: _isInitializing ? null : _toggle,
          icon: Icon(_isListening ? Icons.stop_circle_outlined : Icons.mic_none_rounded),
          label: Text(
            _isInitializing
                ? 'Đang khởi tạo...'
                : _isListening
                    ? 'Dừng ghi âm'
                    : 'Bắt đầu nói',
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 8),
          Text(
            _error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
      ],
    );
  }
}
