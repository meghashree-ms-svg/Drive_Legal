
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ChatScreen(),
    );
  }
}

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController controller = TextEditingController();

  FlutterTts flutterTts = FlutterTts();
  stt.SpeechToText speech = stt.SpeechToText();

  String botReply = "Ask me traffic rules!";

  Map<String, String> rules = {
    "helmet": "₹1000 fine. Wear helmet for safety.",
    "seatbelt": "₹1000 fine. Seatbelts save lives.",
    "signal": "Signal jumping may lead to ₹5000 fine.",
    "triple": "Triple riding is dangerous and punishable.",
    "drunk": "Drunk driving can cause serious accidents and fines."
  };

  void getReply(String message) async {
    String reply = "Sorry, I don't understand.";

    String lower = message.toLowerCase();

    rules.forEach((key, value) {
      if (lower.contains(key)) {
        reply = value;
      }
    });

    setState(() {
      botReply = reply;
    });

    await flutterTts.speak(reply);
  }

  void startListening() async {
    bool available = await speech.initialize();

    if (available) {
      speech.listen(
        onResult: (result) {
          setState(() {
            controller.text = result.recognizedWords;
          });
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("DriveLegal Chatbot"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                hintText: "Ask traffic rules...",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                ElevatedButton(
                  onPressed: () {
                    getReply(controller.text);
                  },
                  child: const Text("Ask"),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: () {
                    startListening();
                  },
                  child: const Icon(Icons.mic),
                ),
              ],
            ),
            const SizedBox(height: 30),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                botReply,
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}