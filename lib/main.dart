import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const AutoReplyApp());
}

class AutoReplyApp extends StatelessWidget {
  const AutoReplyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'رد تلقائي',
      theme: ThemeData.dark(useMaterial3: true),
      home: const ChatPage(),
    );
  }
}

class ChatMessage {
  final String text;
  final bool isMe;
  final String time;

  ChatMessage({required this.text, required this.isMe, required this.time});
}

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  final Random _random = Random();

  bool _isTyping = false;
  Timer? _replyTimer;

  // عدّل الكلمات والردود هنا حسب اللي تحب
  final List> _rules = [
    {
      'keys': ['سلام', 'اهلا', 'صباح', 'مساء'],
      'replies': ['وعليكم السلام، واش راك؟', 'أهلاً! كاش ما نعاونك؟'],
    },
    {
      'keys': ['وين', 'كيفاش'],
      'replies': ['راني هنا، قولي وش كاين.', 'على حساب واش راك تحوس.'],
    },
    {
      'keys': ['شكرا', 'يعطيك الصحة'],
      'replies': ['بلا مزية!', 'في الخدمة أي وقت.'],
    },
  ];

  final List<String> _fallbackReplies = [
    'وصلت رسالتك 👍',
    'فهمتك، كمل احكي.',
    'صح، وش تحب ندير درك؟',
  ];

  String _nowTime() {
    final now = DateTime.now();
    final h = now.hour.toString().padLeft(2, '0');
    final m = now.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  String _pickReply(String input) {
    final normalized = input.toLowerCase();
    for (final rule in _rules) {
      final keys = rule['keys'] as List<String>;
      final replies = rule['replies'] as List<String>;
      if (keys.any((k) => normalized.contains(k))) {
        return replies[_random.nextInt(replies.length)];
      }
    }
    return _fallbackReplies[_random.nextInt(_fallbackReplies.length)];
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 120,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendMessage() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add(ChatMessage(text: text, isMe: true, time: _nowTime()));
      _isTyping = true;
    });
    _controller.clear();
    _scrollToBottom();

    _replyTimer?.cancel();
    final delayMs = 900 + min(text.length * 45, 1800);

    _replyTimer = Timer(Duration(milliseconds: delayMs), () {
      if (!mounted) return;
      setState(() {
        _messages.add(
          ChatMessage(text: _pickReply(text), isMe: false, time: _nowTime()),
        );
        _isTyping = false;
      });
      _scrollToBottom();
    });
  }

  @override
  void dispose() {
    _replyTimer?.cancel();
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('رد تلقائي', style: TextStyle(fontSize: 16)),
              Text(
                _isTyping ? 'يكتب الآن...' : 'متصل الآن',
                style: const TextStyle(fontSize: 12, color: Colors.greenAccent),
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () {
                _replyTimer?.cancel();
                setState(() {
                  _messages.clear();
                  _isTyping = false;
                });
              },
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(12),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final msg = _messages[index];
                  return Align(
                    alignment:
                        msg.isMe ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.76,
                      ),
                      decoration: BoxDecoration(
                        color: msg.isMe
                            ? const Color(0xFF16A34A)
                            : const Color(0xFF1F2937),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(msg.text, style: const TextStyle(fontSize: 15)),
                          const SizedBox(height: 4),
                          Text(
                            msg.isMe ? '${msg.time} ✓✓' : msg.time,
                            style: const TextStyle(
                              fontSize: 10,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _sendMessage(),
                        decoration: InputDecoration(
                          hintText: 'اكتب رسالة...',
                          filled: true,
                          fillColor: const Color(0xFF1E293B),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FloatingActionButton.small(
                      onPressed: _sendMessage,
                      child: const Icon(Icons.send),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
