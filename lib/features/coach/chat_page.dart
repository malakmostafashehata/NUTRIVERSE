import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart' hide Text;
import 'package:nutriverse/core/l10n.dart';
import 'package:nutriverse/core/theme_toggle.dart';
import 'package:http/http.dart' as http;
import 'package:speech_to_text/speech_to_text.dart';

import 'package:nutriverse/features/home/shell.dart';

// The key is NOT written in the code. Supply it when you start the app:
//   flutter run --dart-define-from-file=env.json      (copy env.json.example first)
// A dart-define is still readable inside a built app, so for a public release
// move the call to a small backend instead.
const _apiKey = String.fromEnvironment('GEMINI_API_KEY');
const _model = String.fromEnvironment('GEMINI_MODEL', defaultValue: 'gemini-3.5-flash-lite');

class _GeminiHttpError implements Exception {
  _GeminiHttpError(this.status, this.body);
  final int status;
  final String body;
  @override
  String toString() => 'Gemini HTTP $status: $body';
}

class DietChatPage extends StatefulWidget {
  const DietChatPage({super.key});

  @override
  State<DietChatPage> createState() => _DietChatPageState();
}

class _DietChatPageState extends State<DietChatPage> {
  final _input = TextEditingController();
  // Only completed exchanges, so errors are never sent back to the model.
  final List<({String role, String text})> _history = [];
  String? _pending;
  String? _error;
  final _speech = SpeechToText();
  bool _listening = false;

  // Records speech and writes it into the text field; the user then presses send.
  Future<void> _toggleRecord() async {
    if (_listening) {
      await _speech.stop();
      if (mounted) setState(() => _listening = false);
      return;
    }
    final ready = await _speech.initialize(
      onStatus: (s) {
        if (mounted) setState(() => _listening = s == SpeechToText.listeningStatus);
      },
      onError: (_) {
        if (mounted) setState(() => _listening = false);
      },
    );
    if (!mounted) return;
    if (!ready) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Recording is not available. Check the microphone permission.')),
      );
      return;
    }
    setState(() => _listening = true);
    await _speech.listen(onResult: (r) {
      if (mounted) _input.text = r.recognizedWords;
    });
  }

  Future<void> _send([String? quick]) async {
    final prompt = (quick ?? _input.text).trim();
    if (prompt.isEmpty || _pending != null) return;
    if (_listening) {
      _speech.cancel();
      _listening = false;
    }
    setState(() {
      _pending = prompt;
      _error = null;
    });
    if (quick == null) _input.clear();

    try {
      final reply = await _fetch(prompt);
      if (!mounted) return;
      setState(() => _history.addAll([(role: 'user', text: prompt), (role: 'model', text: reply)]));
    } catch (e) {
      debugPrint('Diet coach: $e');
      if (!mounted) return;
      if (_input.text.isEmpty) _input.text = prompt;
      setState(() => _error = _friendlyError(e));
    }
    if (mounted) setState(() => _pending = null);
  }

  /// Turns a failure into a message that says what to fix.
  String _friendlyError(Object e) {
    if (_apiKey.isEmpty) {
      return 'The coach has no API key. Start the app with '
          '--dart-define-from-file=env.json (see env.json.example) or run it '
          'from VS Code with the "NutriVerse (with Gemini key)" launch profile.';
    }
    if (e is _GeminiHttpError) {
      switch (e.status) {
        case 400:
          return 'Gemini rejected the request (400). The API key is probably '
              'invalid or was copied with extra characters.';
        case 401:
        case 403:
          return 'Gemini refused this API key (${e.status}). It may be revoked, '
              'restricted to other apps, or the Generative Language API is not '
              'enabled for its project.';
        case 404:
          return 'The model "$_model" was not found. Set GEMINI_MODEL to a '
              'model your key can use, for example gemini-2.5-flash.';
        case 429:
          return 'Gemini says the free quota is used up (429). Wait a minute '
              'and try again.';
        default:
          return 'Gemini returned an error (${e.status}). Please try again.';
      }
    }
    if (e is TimeoutException) {
      return 'The coach took too long to answer. Check your internet and try again.';
    }
    return 'Could not reach the coach. Check your internet connection.';
  }

  Future<String> _fetch(String prompt) async {
    if (_apiKey.isEmpty) throw StateError('GEMINI_API_KEY is missing');
    final response = await http
        .post(
          Uri.parse('https://generativelanguage.googleapis.com/v1beta/models/$_model:generateContent'),
          headers: {'Content-Type': 'application/json', 'x-goog-api-key': _apiKey},
          body: jsonEncode({
            'systemInstruction': {
              'parts': [
                {
                  'text': 'You are the NutriVerse diet and nutrition assistant. Reply concisely in plain '
                      'English without Markdown. Do not diagnose. Never suggest foods containing the '
                      "user's allergens. Refer medication questions to a doctor or pharmacist.\n"
                      'User profile: $coachContext'
                }
              ]
            },
            'contents': [
              for (final t in [..._history, (role: 'user', text: prompt)])
                {
                  'role': t.role,
                  'parts': [
                    {'text': t.text}
                  ]
                }
            ],
            'generationConfig': {'maxOutputTokens': 2048},
          }),
        )
        .timeout(const Duration(seconds: 30));

    if (response.statusCode != 200) {
      throw _GeminiHttpError(response.statusCode, response.body);
    }
    final data = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    final parts = (data['candidates'] as List?)?.firstOrNull?['content']?['parts'] as List?;
    final text = (parts ?? []).map((p) => p['text'] ?? '').join().trim();
    if (text.isEmpty) throw Exception('Empty response');
    return text;
  }

  @override
  void dispose() {
    _speech.cancel();
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final turns = [
      (role: 'model', text: 'Ask me about calories, macros, meal swaps or meal planning. This is general guidance, not medical advice.'),
      ..._history,
      if (_pending != null) ...[(role: 'user', text: _pending!), (role: 'model', text: 'Thinking...')],
      if (_error != null) (role: 'model', text: _error!),
    ];

    return Scaffold(
      appBar: AppBar(actions: const [ThemeToggleButton()], 
        title: const Row(children: [
          CircleAvatar(backgroundColor: Color(0xFFD8D92E), child: Icon(Icons.eco, color: Color(0xFF14220C))),
          SizedBox(width: 12),
          Text('Diet Coach'),
        ]),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Wrap(spacing: 8, runSpacing: 4, children: [
              for (final q in ['High-protein breakfast', 'Macro balance tip', 'Healthy snack swap'])
                ActionChip(label: Text(q), onPressed: () => _send(q)),
            ]),
          ),
          Expanded(
            // Reversed so the newest message stays in view.
            child: ListView.builder(
              reverse: true,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              itemCount: turns.length,
              itemBuilder: (_, i) {
                final t = turns[turns.length - 1 - i];
                final user = t.role == 'user';
                return Align(
                  alignment: user ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 5),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    constraints: const BoxConstraints(maxWidth: 420),
                    decoration: BoxDecoration(
                      color: user ? cs.primary : cs.surfaceContainerHighest,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(20),
                        topRight: const Radius.circular(20),
                        bottomLeft: Radius.circular(user ? 20 : 4),
                        bottomRight: Radius.circular(user ? 4 : 20),
                      ),
                    ),
                    child: SelectableText(t.text, style: TextStyle(color: user ? cs.onPrimary : cs.onSurface, height: 1.4)),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              Expanded(
                child: TextField(
                  controller: _input,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _send(),
                  decoration: InputDecoration(
                    hintText: _listening ? 'Listening...' : 'Ask about your diet...',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: _listening ? 'Stop recording' : 'Record',
                onPressed: _pending == null ? _toggleRecord : null,
                icon: Icon(_listening ? Icons.stop_circle : Icons.mic, color: _listening ? Colors.red : null),
              ),
              IconButton.filled(
                tooltip: 'Send',
                onPressed: _pending == null ? () => _send() : null,
                icon: const Icon(Icons.send, color: Colors.white),
              ),
            ]),
          ),
          ]),
        ),
      ),
    );
  }
}
