import 'package:speech_to_text/speech_recognition_result.dart';
import 'reply.dart';

import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';

const Color kFilaGreenDark = Color(0xFF00995D);
const Color kFilaGreenLight = Color(0xFF84C546);
const Color kOffWhite = Color(0xFFF9F9F9);
const Color kCharcoal = Color(0xFF333333);
const Color kRecordingRed = Color(0xFFE53935);

void main() {
  runApp(const FilaTicketApp());
}

class FilaTicketApp extends StatelessWidget {
  const FilaTicketApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fila • Demo',
      theme: ThemeData(
        primaryColor: kFilaGreenDark,
        scaffoldBackgroundColor: kOffWhite,
        fontFamily: 'Roboto',
      ),
      debugShowCheckedModeBanner: false,
      home: const TicketScreen(),
    );
  }
}

class TicketScreen extends StatefulWidget {
  const TicketScreen({super.key});

  @override
  State<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends State<TicketScreen> {
  bool _isListening = false;
  bool _isTextMode = false;
  String _displayText =
      'Demonstração. Diga ou digite A12 ou B20 para consultar uma senha fictícia.';

  final TextEditingController _textController = TextEditingController();
  final SpeechToText _speechToText = SpeechToText();
  final FlutterTts _flutterTts = FlutterTts();

  @override
  void initState() {
    super.initState();
    _initSpeechAndTts();
  }

  Future<void> _initSpeechAndTts() async {
    final hasPermission = await _speechToText.initialize();
    if (!mounted) return;
    if (!hasPermission) {
      _isTextMode = true;
      if (!mounted) return;
      setState(() {
        _displayText =
            'Não foi possível acessar o microfone. Verifique as permissões do app.';
      });
      return;
    }

    await _flutterTts.setLanguage('pt-BR');
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setPitch(1.0);

    await _speak(_displayText);
  }

  Future<void> _speak(String text) async {
    if (text.trim().isEmpty) return;
    await _flutterTts.speak(text);
  }

  Future<void> _startListening() async {
    await _flutterTts.stop();

    await _speechToText.listen(
      onResult: _onSpeechResult,
      listenOptions: SpeechListenOptions(localeId: 'pt_BR'),
    );

    if (!mounted) return;
    setState(() {
      _isListening = true;
      _displayText = 'Estou ouvindo...';
    });
  }

  Future<void> _stopListening() async {
    await _speechToText.stop();
    if (!mounted) return;
    setState(() {
      _isListening = false;
    });
  }

  void _onSpeechResult(SpeechRecognitionResult result) {
    if (result.finalResult) {
      final recognizedText = result.recognizedWords.trim();

      if (!mounted) return;
      setState(() {
        _displayText = '"$recognizedText"';
        _isListening = false;
      });

      if (recognizedText.isNotEmpty) {
        _respond(recognizedText);
      }
    }
  }

  Future<void> _respond(String message) async {
    if (message.trim().isEmpty) return;
    if (!mounted) return;
    setState(() => _displayText = reply(message));
    await _speak(_displayText);
  }

  @override
  void dispose() {
    _textController.dispose();
    _speechToText.cancel();
    _flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final fontSize = constraints.maxWidth < 600 ? 28.0 : 40.0;

          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SizedBox(height: 1),
                  Expanded(
                    child: Center(
                      child: Text(
                        _displayText,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: fontSize,
                          color: kCharcoal,
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                    ),
                  ),
                  _buildInputControls(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildInputControls() {
    return Column(
      children: [
        _isTextMode ? _buildTextInput() : _buildVoiceInput(),
        const SizedBox(height: 20),
        TextButton(
          onPressed: () {
            if (!mounted) return;
            setState(() {
              _isTextMode = !_isTextMode;
              if (!_isTextMode && _isListening) {
                _stopListening();
              }
            });
          },
          child: Text(
            _isTextMode ? 'Prefiro falar' : 'Prefiro digitar',
            style: const TextStyle(
              color: kFilaGreenDark,
              fontSize: 16,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVoiceInput() {
    return SizedBox(
      width: 120,
      height: 120,
      child: ElevatedButton(
        onPressed:
            _speechToText.isNotListening ? _startListening : _stopListening,
        style: ElevatedButton.styleFrom(
          backgroundColor: _isListening ? kRecordingRed : kFilaGreenDark,
          shape: const CircleBorder(),
          padding: const EdgeInsets.all(30),
        ),
        child: Icon(
          _isListening ? Icons.mic_off : Icons.mic,
          color: Colors.white,
          size: 50,
        ),
      ),
    );
  }

  Widget _buildTextInput() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _textController,
            style: const TextStyle(fontSize: 20),
            decoration: InputDecoration(
              hintText: 'Exemplo A12',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: const BorderSide(color: Colors.grey),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: const BorderSide(color: kFilaGreenDark, width: 2),
              ),
            ),
            onSubmitted: (text) {
              if (text.trim().isNotEmpty) {
                _respond(text);
                _textController.clear();
              }
            },
          ),
        ),
        const SizedBox(width: 12),
        ElevatedButton(
          onPressed: () {
            final text = _textController.text.trim();
            if (text.isNotEmpty) {
              _respond(text);
              _textController.clear();
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: kFilaGreenDark,
            shape: const CircleBorder(),
            padding: const EdgeInsets.all(20),
          ),
          child: const Icon(Icons.send, color: Colors.white, size: 28),
        ),
      ],
    );
  }
}
