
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
  bool isAwake = false;
  bool isListening = false;

  final stt.SpeechToText speech = stt.SpeechToText();
  final FlutterTts flutterTts = FlutterTts();

  final TextEditingController controller =
      TextEditingController();

  final List<String> messages = [];

  @override
  void initState() {
    super.initState();
    requestMicPermission();
  }

  @override
  void dispose() {
    controller.dispose();
    speech.stop();
    flutterTts.stop();
    super.dispose();
  }

  Future<void> requestMicPermission() async {
    await Permission.microphone.request();
  }

  Future<void> startListening() async {
    var permission = await Permission.microphone.status;

    if (!permission.isGranted) {
      permission = await Permission.microphone.request();
    }

    if (!permission.isGranted) return;

    bool available = await speech.initialize(
      onStatus: (status) {
        if (!mounted) return;
        setState(() {
          isListening = status == 'listening';
        });
      },
      onError: (error) {
        debugPrint('Speech error: $error');
      },
    );

    if (!available) return;

    setState(() {
      isAwake = true;
      isListening = true;
    });

    speech.listen(
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 3),
      onResult: (result) async {
        String command =
            result.recognizedWords.toLowerCase().trim();

        if (result.finalResult && command.isNotEmpty) {
          if (mounted) {
            setState(() {
              messages.add('You: $command');
            });
          }

          if (command.contains('hb')) {
            await speech.stop();

            if (!mounted) return;

            setState(() {
              isAwake = true;
              isListening = false;
            });

            if (isTamil(command)) {
              await speak(
                'வணக்கம்! நான் கேட்கிறேன்.',
                tamil: true,
              );
            } else {
              await speak(
                'Yes, I am listening. How can I help you?',
              );
            }
          }
        }
      },
    );
  }

  Future<void> speak(
    String text, {
    bool tamil = false,
  }) async {
    await flutterTts.setLanguage(
      tamil ? 'ta-IN' : 'en-US',
    );

    await flutterTts.setSpeechRate(0.45);
    await flutterTts.speak(text);
  }

  bool isTamil(String text) {
    return RegExp(r'[\u0B80-\u0BFF]').hasMatch(text);
  }

  Future<void> toggleAssistant() async {
    if (isListening) {
      await speech.stop();

      if (!mounted) return;

      setState(() {
        isListening = false;
        isAwake = false;
      });
    } else {
      await startListening();
    }
  }

  void sendMessage() {
    if (controller.text.trim().isEmpty) return;

    setState(() {
      messages.add('You: ${controller.text.trim()}');
      messages.add('HB: AI connection coming soon, sir!');
      controller.clear();
    });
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
                    color: isAwake
                        ? Colors.greenAccent
                        : Colors.cyanAccent,
                    width: 3,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: isAwake
                          ? Colors.greenAccent.withOpacity(0.4)
                          : Colors.cyanAccent.withOpacity(0.4),
                      blurRadius: 35,
                      spreadRadius: 8,
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    isAwake ? 'HB' : 'AI',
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
              isListening
                  ? 'HB IS LISTENING'
                  : isAwake
                      ? 'HB IS AWAKE'
                      : 'HB IS STANDBY',
              style: TextStyle(
                color: isAwake
                    ? Colors.greenAccent
                    : Colors.cyanAccent,
                fontSize: 18,
                letterSpacing: 3,
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'Tap the AI core to activate',
              style: TextStyle(color: Colors.white54),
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
                      style: const TextStyle(
                        color: Colors.white,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Talk to HB...',
                        hintStyle: const TextStyle(
                          color: Colors.white54,
                        ),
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
