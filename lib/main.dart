
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:permission_handler/permission_handler.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const HBAIApp());
}

class HBAIApp extends StatelessWidget {
  const HBAIApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'HB AI',
      theme: ThemeData.dark(),
      home: const JarvisHome(),
    );
  }
}

class JarvisHome extends StatefulWidget {
  const JarvisHome({super.key});

  @override
  State<JarvisHome> createState() => _JarvisHomeState();
}

class _JarvisHomeState extends State<JarvisHome> {
  final stt.SpeechToText speech = stt.SpeechToText();
  final FlutterTts tts = FlutterTts();
  final TextEditingController controller = TextEditingController();

  final List<String> messages = [];

  bool isAwake = false;
  bool isListening = false;
  bool speechReady = false;

  @override
  void initState() {
    super.initState();
    setupTts();
  }

  Future<void> setupTts() async {
    await tts.setLanguage('en-US');
    await tts.setSpeechRate(0.45);
    await tts.setVolume(1.0);
  }

  Future<void> speak(String text, {bool tamil = false}) async {
    await speech.stop();

    if (mounted) {
      setState(() => isListening = false);
    }

    await tts.setLanguage(tamil ? 'ta-IN' : 'en-US');
    await tts.speak(text);
  }

  bool isTamil(String text) {
    return RegExp(r'[\u0B80-\u0BFF]').hasMatch(text);
  }

  
Future<void> toggleAssistant() async {
  try {
    setState(() {
      messages.add('HB: Button clicked!');
    });

    if (isListening) {
      await speech.stop();
      setState(() {
        isListening = false;
        isAwake = false;
      });
      return;
    }

    setState(() {
      messages.add('HB: Checking microphone permission...');
    });

    final permission = await Permission.microphone.request();

    if (!permission.isGranted) {
      setState(() {
        messages.add('HB: Microphone permission denied!');
      });
      return;
    }

    setState(() {
      messages.add('HB: Microphone permission granted!');
    });

    speechReady = await speech.initialize(
      onStatus: (status) {
        debugPrint('Speech status: $status');
        if (mounted && status == 'notListening') {
          setState(() => isListening = false);
        }
      },
      onError: (error) {
        debugPrint('Speech error: $error');
        if (mounted) {
          setState(() {
            isListening = false;
            messages.add('HB Error: ${error.errorMsg}');
          });
        }
      },
    );

    if (!speechReady) {
      setState(() {
        messages.add('HB: Speech recognition unavailable!');
      });
      return;
    }

    setState(() {
      isAwake = true;
      isListening = true;
      messages.add('HB: Listening...');
    });

    await speech.listen(
      listenFor: const Duration(seconds: 60),
      pauseFor: const Duration(seconds: 5),
      onResult: (result) async {
        if (!result.finalResult) return;

        final command = result.recognizedWords.trim();
        if (command.isEmpty) return;

        setState(() {
          messages.add('You: $command');
        });

        if (command.toLowerCase().contains('hb')) {
          await speak('Yes, I am listening.');
        }
      },
    );
  } catch (e) {
    if (mounted) {
      setState(() {
        isListening = false;
        messages.add('HB Error: $e');
      });
    }
  }
}

  void sendMessage() {
    final text = controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      messages.add('You: $text');
      messages.add('HB: AI connection coming soon!');
      controller.clear();
    });
  }

  @override
  void dispose() {
    speech.stop();
    tts.stop();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF050B18),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 30),
            const Text(
              'H B   A I',
              style: TextStyle(
                fontSize: 32,
                color: Colors.cyanAccent,
                fontWeight: FontWeight.bold,
                letterSpacing: 5,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'YOUR PERSONAL AI ASSISTANT',
              style: TextStyle(
                color: Colors.blueGrey,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 45),
            GestureDetector(
              onTap: toggleAssistant,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                width: 190,
                height: 190,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF09182E),
                  border: Border.all(
                    color: isListening
                        ? Colors.greenAccent
                        : Colors.cyanAccent,
                    width: 3,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: isListening
                          ? Colors.greenAccent.withOpacity(0.4)
                          : Colors.cyanAccent.withOpacity(0.4),
                      blurRadius: 35,
                      spreadRadius: 8,
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    isListening ? 'HB' : 'AI',
                    style: const TextStyle(
                      fontSize: 60,
                      color: Colors.cyanAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 25),
            Text(
              isListening ? 'HB IS LISTENING' : 'HB IS STANDBY',
              style: TextStyle(
                color: isListening
                    ? Colors.greenAccent
                    : Colors.cyanAccent,
                fontSize: 18,
                letterSpacing: 3,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              isListening
                  ? 'Speak now... Tap to stop'
                  : 'Tap the AI core to activate',
              style: const TextStyle(color: Colors.white54),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text(
                      messages[index],
                      style: const TextStyle(
                        color: Colors.cyanAccent,
                        fontSize: 16,
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Talk to HB...',
                        hintStyle:
                            const TextStyle(color: Colors.white54),
                        filled: true,
                        fillColor: const Color(0xFF101D30),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton(
                    onPressed: sendMessage,
                    icon: const Icon(
                      Icons.send,
                      color: Colors.cyanAccent,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
