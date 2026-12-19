
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:permission_handler/permission_handler.dart';
void main() {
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
  final stt.SpeechToText speech = stt.SpeechToText();
bool isListening = false;
  final FlutterTts flutterTts = FlutterTts();
  
  @override
void initState() {
  super.initState();

  requestMicPermission();
}
  Future<void> requestMicPermission() async {
  var status = await Permission.microphone.request();

  if (status.isGranted) {
    void startListening() async {
  bool available = await speech.initialize(
    onStatus: (status) {
      debugPrint("Speech status: $status");
    },
    onError: (error) {
      debugPrint("Speech error: $error");
    },
  );

  if (!available) return;

  setState(() {
    isListening = true;
  });

  speech.listen(
    listenFor: const Duration(seconds: 30),
    pauseFor: const Duration(seconds: 3),
    onResult: (result) {
      String command =
          result.recognizedWords.toLowerCase().trim();

      if (command.contains("hb")) {
  speech.stop();

  setState(() {
    isAwake = true;
    speak("Yes, I am listening. How can I help you?");
    isListening = false;
  });

  if (isTamil(command)) {
  speak("வணக்கம்! நான் கேட்கிறேன்.", tamil: true);
} else {
  speak("Hello! I am listening.", tamil: false);
  }      }
      }
    },
  );
    }
    Future<void> speak(String text, {bool tamil = false}) async {
  if (tamil) {
    await flutterTts.setLanguage("ta-IN");
  } else {
    await flutterTts.setLanguage("en-US");
  }

  await flutterTts.setSpeechRate(0.45);
  await flutterTts.speak(text);
    }
    bool isTamil(String text) {
  return RegExp(r'[\u0B80-\u0BFF]').hasMatch(text);
    }
  void toggleAssistant() {
    setState(() {
      isAwake = !isAwake;
    });
  }

  void sendMessage() {
    if (controller.text.trim().isEmpty) return;

    setState(() {
      messages.add("You: ${controller.text.trim()}");
      messages.add("HB: AI connection coming soon, sir!");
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
              "H B   A I",
              style: TextStyle(
                fontSize: 32,
                color: Colors.cyanAccent,
                fontWeight: FontWeight.bold,
                letterSpacing: 5,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              "YOUR PERSONAL AI ASSISTANT",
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
                    isAwake ? "HB" : "AI",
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
              isAwake ? "HB IS AWAKE" : "HB IS STANDBY",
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
              "Tap the AI core to activate",
              style: TextStyle(color: Colors.white54),
            ),

            const SizedBox(height: 20),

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
                        hintText: "Talk to HB...",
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
