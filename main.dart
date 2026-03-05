import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_tts/flutter_tts.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const JarvisApp());
}

class JarvisApp extends StatelessWidget {
  const JarvisApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: JarvisHome(),
    );
  }
}

class JarvisHome extends StatefulWidget {
  const JarvisHome({super.key});

  @override
  State<JarvisHome> createState() => _JarvisHomeState();
}

class _JarvisHomeState extends State<JarvisHome>
    with WidgetsBindingObserver {
  final TextEditingController controller = TextEditingController();
  final ScrollController scrollController = ScrollController();
  final FlutterTts tts = FlutterTts();

  List<Map<String, String>> messages = [
    {
      "role": "system",
      "content":
          "You are JARVIS, an advanced AI assistant. Address the user as Sir."
    }
  ];

  final String apiKey = ""; // 🔐 Insert your key

  bool isMuted = false;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    controller.dispose();
    scrollController.dispose();
    tts.stop();
    super.dispose();
  }

  // 🔥 Prevent grey screen when app resumes during speech
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      tts.stop();
    }
  }

  Future<void> stopSpeaking() async {
    await tts.stop();
  }

  Future<void> speak(String text) async {
    try {
      if (isMuted) return;
      await stopSpeaking();
      await tts.speak(text);
    } catch (e) {
      debugPrint("TTS error: $e");
    }
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    await stopSpeaking();

    setState(() {
      messages.add({"role": "user", "content": text});
      isLoading = true;
    });

    controller.clear();
    scrollToBottom();

    try {
      final response = await http.post(
        Uri.parse("https://api.groq.com/openai/v1/chat/completions"),
        headers: {
          "Authorization": "Bearer $apiKey",
          "Content-Type": "application/json"
        },
        body: jsonEncode({
          "model": "llama-3.1-8b-instant",
          "messages": messages,
          "temperature": 0.7
        }),
      );

      final data = jsonDecode(response.body);
      final aiReply =
          data["choices"][0]["message"]["content"] ?? "No response.";

      setState(() {
        messages.add({"role": "assistant", "content": aiReply});
        isLoading = false;
      });

      scrollToBottom();
      await speak(aiReply);
    } catch (e) {
      setState(() {
        isLoading = false;
        messages.add({
          "role": "assistant",
          "content": "Network error occurred, Sir."
        });
      });
    }
  }

  void scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 300), () {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void clearChat() async {
    await stopSpeaking();
    setState(() {
      messages = [
        {
          "role": "system",
          "content":
              "You are JARVIS, an advanced AI assistant. Address user as Sir."
        }
      ];
    });
  }

  void toggleMute() async {
    if (!isMuted) {
      await stopSpeaking();
    }
    setState(() {
      isMuted = !isMuted;
    });
  }

  Widget buildMessage(Map<String, String> msg) {
    if (msg["role"] == "system") return const SizedBox();

    bool isUser = msg["role"] == "user";

    return Align(
      alignment:
          isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.6),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isUser ? Colors.orangeAccent : Colors.cyanAccent,
            width: 1.5,
          ),
        ),
        child: Text(
          msg["content"]!,
          style: TextStyle(
            color: isUser ? Colors.orangeAccent : Colors.cyanAccent,
            fontSize: 15,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text(
          "J.A.R.V.I.S",
          style: TextStyle(color: Colors.cyanAccent),
        ),
        actions: [
          IconButton(
            icon: Icon(
              isMuted ? Icons.volume_off : Icons.volume_up,
              color: Colors.cyanAccent,
            ),
            onPressed: toggleMute,
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.orangeAccent),
            onPressed: clearChat,
          ),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              "assets/background.jpg",
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: Container(
              color: Colors.black.withOpacity(0.4),
            ),
          ),
          Column(
            children: [
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  itemCount: messages.length,
                  itemBuilder: (context, index) =>
                      buildMessage(messages[index]),
                ),
              ),
              if (isLoading)
                const Padding(
                  padding: EdgeInsets.all(8.0),
                  child: CircularProgressIndicator(
                    color: Colors.cyanAccent,
                  ),
                ),
              Container(
                padding: const EdgeInsets.all(8),
                color: Colors.black.withOpacity(0.6),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: controller,
                        style:
                            const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          hintText: "Type your command, Sir...",
                          hintStyle:
                              TextStyle(color: Colors.white54),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.send,
                          color: Colors.orangeAccent),
                      onPressed: () =>
                          sendMessage(controller.text),
                    ),
                  ],
                ),
              )
            ],
          ),
        ],
      ),
    );
  }
}
