import 'dart:async';
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/chat_message.dart';
import '../services/voicebot_api_service.dart';
import '../services/stt_service.dart';
import '../services/tts_service.dart';

enum VoicebotState {
  idle,
  recording,
  thinking,
  speaking,
}

class VoicebotNotifier extends StateNotifier<VoicebotState> {
  final Ref _ref;
  final VoicebotApiService _apiService;
  final SttService _sttService;
  final TtsService _ttsService;

  StreamSubscription<String>? _chatSubscription;
  bool _isInitialized = false;

  VoicebotNotifier(this._ref, this._apiService, this._sttService, this._ttsService)
      : super(VoicebotState.idle);

  Future<void> initialize() async {
    if (_isInitialized) return;

    await _sttService.initialize();
    await _ttsService.initialize();
    _isInitialized = true;
  }

  Future<void> startRecording() async {
    if (state != VoicebotState.idle) return;

    state = VoicebotState.recording;
    await _sttService.startListening();
  }

  Future<void> stopRecording() async {
    if (state != VoicebotState.recording) return;

    state = VoicebotState.thinking;
    final transcript = await _sttService.stopListening();

    if (transcript.isNotEmpty) {
      // Add user message
      final userMessage = ChatMessage(
        role: MessageRole.user,
        content: transcript,
        timestamp: DateTime.now(),
      );
      _ref.read(messagesProvider.notifier).addMessage(userMessage);

      // Start chat streaming
      await _startChatStreaming(transcript);
    } else {
      state = VoicebotState.idle;
    }
  }

  Future<void> _startChatStreaming(String userMessage) async {
    try {
      final messagesNotifier = _ref.read(messagesProvider.notifier);
      final history = _ref.read(messagesProvider).map((msg) => msg.toJson()).toList();

      // Add empty assistant message that will be filled with streaming content
      final assistantMessage = ChatMessage(
        role: MessageRole.assistant,
        content: 'Thinking...',
        timestamp: DateTime.now(),
      );
      messagesNotifier.addMessage(assistantMessage);

      // Track if it's the first chunk so we can replace "Thinking..."
      bool isFirstChunk = true;

      _chatSubscription = _apiService.streamChat(userMessage, history).listen(
        (token) {
          if (isFirstChunk) {
            messagesNotifier.replaceLastMessage(token);
            isFirstChunk = false;
          } else {
            messagesNotifier.appendToken(token);
          }
        },
        onDone: () async {
          // Chat streaming complete, start TTS
          state = VoicebotState.speaking;
          final lastMsg = _ref.read(messagesProvider).last;
          await _playTtsResponse(lastMsg.content);
        },
        onError: (error) {
          print('Chat streaming error: $error');
          state = VoicebotState.idle;
        },
      );
    } catch (e) {
      print('Error starting chat streaming: $e');
      state = VoicebotState.idle;
    }
  }

  Future<void> _playTtsResponse(String text) async {
    try {
      await _ttsService.speak(text);
      state = VoicebotState.idle;
    } catch (e) {
      print('TTS error: $e');
      state = VoicebotState.idle;
    }
  }

  void clearChat() {
    _ref.read(messagesProvider.notifier).clear();
    _chatSubscription?.cancel();
    _ttsService.stop();
    state = VoicebotState.idle;
  }

  @override
  void dispose() {
    _chatSubscription?.cancel();
    _sttService.dispose();
    _ttsService.dispose();
    super.dispose();
  }
}

final voicebotProvider = StateNotifierProvider<VoicebotNotifier, VoicebotState>(
  (ref) => VoicebotNotifier(
    ref,
    VoicebotApiService(),
    SttService(),
    TtsService(),
  ),
);

class MessagesNotifier extends StateNotifier<List<ChatMessage>> {
  MessagesNotifier() : super([]);

  void addMessage(ChatMessage message) {
    state = [...state, message];
  }

  void appendToken(String token) {
    if (state.isEmpty) return;
    final last = state.last;
    final newList = List<ChatMessage>.from(state);
    newList[newList.length - 1] = ChatMessage(
      role: last.role,
      content: last.content + token,
      timestamp: last.timestamp,
    );
    state = newList;
  }

  void replaceLastMessage(String newContent) {
    if (state.isEmpty) return;
    final last = state.last;
    final newList = List<ChatMessage>.from(state);
    newList[newList.length - 1] = ChatMessage(
      role: last.role,
      content: newContent,
      timestamp: last.timestamp,
    );
    state = newList;
  }

  void clear() {
    state = [];
  }
}

final messagesProvider = StateNotifierProvider<MessagesNotifier, List<ChatMessage>>((ref) {
  return MessagesNotifier();
});
