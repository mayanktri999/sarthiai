import 'package:speech_to_text/speech_to_text.dart' as stt;

class SttService {
  final stt.SpeechToText _speechToText = stt.SpeechToText();
  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;

    _isInitialized = await _speechToText.initialize(
      onError: (error) => print('STT Error: $error'),
      onStatus: (status) => print('STT Status: $status'),
    );
  }

  Future<void> startListening() async {
    if (!_isInitialized) return;

    await _speechToText.listen(
      onResult: (result) {
        print('STT Result: ${result.recognizedWords}');
      },
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 5),
      listenOptions: stt.SpeechListenOptions(partialResults: true),
      localeId: 'en_US',
    );
  }

  Future<String> stopListening() async {
    if (!_isInitialized) return '';

    await _speechToText.stop();
    final lastResult = _speechToText.lastRecognizedWords;
    return lastResult.trim();
  }

  bool get isListening => _speechToText.isListening;

  void dispose() {
    _speechToText.stop();
  }
}
