import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;

// ChatMessage Model
class ChatmessageModel {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  ChatmessageModel({
    required this.text,
    required this.isUser,
    required this.timestamp,
  });
}

class AIHistoryScreen extends StatefulWidget {
  const AIHistoryScreen({super.key});

  @override
  State<AIHistoryScreen> createState() => _AIHistoryScreenState();
}

class _AIHistoryScreenState extends State<AIHistoryScreen>
    with TickerProviderStateMixin {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatmessageModel> _messages = [];
  bool _isTyping = false;
  final FocusNode _focusNode = FocusNode();

  final String _apiKey = "AIzaSyAG9e7c671xzR3OEJ6IVIs2H3cdL419VqU";

  static const primaryColor = Color(0xFFF87443);
  static const lightOrange = Color(0xFFFFF5F0);
  static const backgroundColor = Color(0xFFFAFAFA);

  @override
  void initState() {
    super.initState();
    _messages.add(ChatmessageModel(
      text:
          '👋 Hello! I\'m your Fort History AI Assistant.\n\nAsk me anything about forts:\n• History of any fort (Red Fort, Agra Fort, etc.)\n• Architecture and design\n• Historical events and battles\n• Rulers and dynasties\n• Best time to visit\n• Tourist information',
      isUser: false,
      timestamp: DateTime.now(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallDevice = screenWidth < 360;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
         title: Text('Fort History AI',
            style: GoogleFonts.poppins(
                fontSize: 22, fontWeight: FontWeight.w600)),
        centerTitle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
        ),
        backgroundColor: const Color(0xFFF87443),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Expanded(child: _buildMessageList()),
          _buildMessageInput(),
        ],
      ),
    );
  }

  Widget _buildMessageList() {
    return ListView.builder(
      controller: _scrollController,
      padding: EdgeInsets.symmetric(
        horizontal: MediaQuery.of(context).size.width * 0.04,
        vertical: 16,
      ),
      itemCount: _messages.length + (_isTyping ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == _messages.length && _isTyping) {
          return _buildTypingIndicator();
        }
        return AnimatedMessageBubble(
          message: _messages[index],
          key: ValueKey(_messages[index].timestamp),
        );
      },
    );
  }

  Widget _buildTypingIndicator() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12, left: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [lightOrange, lightOrange.withOpacity(0.8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: primaryColor.withOpacity(0.25), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Text(
          "Typing...",
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: Colors.black87,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildMessageInput() {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallDevice = screenWidth < 360;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: screenWidth * 0.04,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Container(
                constraints: const BoxConstraints(maxHeight: 120),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [lightOrange, lightOrange.withOpacity(0.7)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: primaryColor.withOpacity(0.25),
                    width: 1.5,
                  ),
                ),
                child: TextField(
                  controller: _messageController,
                  focusNode: _focusNode,
                  maxLines: null,
                  textInputAction: TextInputAction.send,
                  style: GoogleFonts.poppins(
                    fontSize: isSmallDevice ? 13.5 : 14.5,
                    color: Colors.black87,
                    fontWeight: FontWeight.w500,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Ask about any fort...',
                    hintStyle: GoogleFonts.poppins(
                      fontSize: isSmallDevice ? 13.5 : 14.5,
                      color: Colors.grey.shade500,
                      fontWeight: FontWeight.w400,
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: isSmallDevice ? 14 : 16,
                      vertical: 12,
                    ),
                    prefixIcon: Container(
                      margin: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.search,
                          color: primaryColor, size: isSmallDevice ? 18 : 20),
                    ),
                  ),
                  onSubmitted: (_) => sendMessage(),
                ),
              ),
            ),
            SizedBox(width: screenWidth * 0.025),
            GestureDetector(
              onTap: sendMessage,
              child: Container(
                padding: EdgeInsets.all(isSmallDevice ? 12 : 13),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [primaryColor, primaryColor.withOpacity(0.85)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: primaryColor.withOpacity(0.4),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(Icons.send_rounded,
                    color: Colors.black, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void sendMessage() async {
    if (_messageController.text.trim().isEmpty) return;
    final userText = _messageController.text.trim();

    setState(() {
      _messages.add(ChatmessageModel(
        text: userText,
        isUser: true,
        timestamp: DateTime.now(),
      ));
      _isTyping = true;
    });

    _messageController.clear();
    _focusNode.unfocus();
    scrollToBottom();

    setState(() {
      _messages.add(ChatmessageModel(
        text: '',
        isUser: false,
        timestamp: DateTime.now(),
      ));
    });

    final url = Uri.parse(
        "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash-exp:streamGenerateContent?alt=sse&key=$_apiKey");

    final headers = {"Content-Type": "application/json"};
    final body = jsonEncode({
      "contents": [
        {
          "parts": [
            {
              "text":
                  """You are a Fort History AI Assistant. Provide CONCISE answers about forts in exactly 3–4 lines maximum.

Topics:
- History, architecture, rulers, battles, tourism.

User’s question: $userText"""
            }
          ]
        }
      ],
      "generationConfig": {"temperature": 0.7, "maxOutputTokens": 150}
    });

    final request = http.Request("POST", url)
      ..headers.addAll(headers)
      ..body = body;

    String accumulatedText = '';

    try {
      final response = await request.send();

      if (response.statusCode == 200) {
        await for (var chunk in response.stream.transform(utf8.decoder)) {
          final lines = chunk.split('\n');
          for (var line in lines) {
            if (line.isEmpty || !line.startsWith('data: ')) continue;
            final jsonStr = line.substring(6);
            if (jsonStr.trim().isEmpty) continue;
            try {
              final jsonData = jsonDecode(jsonStr);
              final candidates = jsonData['candidates'];
              if (candidates != null && candidates.isNotEmpty) {
                final content = candidates[0]['content'];
                if (content != null) {
                  final parts = content['parts'];
                  if (parts != null && parts.isNotEmpty) {
                    final text = parts[0]['text'];
                    if (text != null) {
                      accumulatedText += text;
                      setState(() {
                        _messages[_messages.length - 1] = ChatmessageModel(
                          text: accumulatedText,
                          isUser: false,
                          timestamp:
                              _messages[_messages.length - 1].timestamp,
                        );
                      });
                      scrollToBottom();
                    }
                  }
                }
              }
            } catch (_) {}
          }
        }

        if (accumulatedText.isEmpty) {
          setState(() {
            _messages[_messages.length - 1] = ChatmessageModel(
              text: "⚠ No response received. Please try again.",
              isUser: false,
              timestamp: _messages[_messages.length - 1].timestamp,
            );
          });
        }
      } else {
        setState(() {
          _messages[_messages.length - 1] = ChatmessageModel(
            text:
                "⚠ API Error (${response.statusCode}). Please check your API key.",
            isUser: false,
            timestamp: _messages[_messages.length - 1].timestamp,
          );
        });
      }
    } catch (e) {
      setState(() {
        _messages[_messages.length - 1] = ChatmessageModel(
          text: "⚠ Connection error: ${e.toString()}",
          isUser: false,
          timestamp: _messages[_messages.length - 1].timestamp,
        );
      });
    }

    setState(() => _isTyping = false);
    scrollToBottom();
  }

  void scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }
}

class AnimatedMessageBubble extends StatefulWidget {
  final ChatmessageModel message;
  const AnimatedMessageBubble({super.key, required this.message});

  @override
  State<AnimatedMessageBubble> createState() => _AnimatedMessageBubbleState();
}

class _AnimatedMessageBubbleState extends State<AnimatedMessageBubble>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _offsetAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  static const primaryColor = Color(0xFFF87443);
  static const lightOrange = Color(0xFFFFF5F0);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..forward();

    _offsetAnimation = Tween<Offset>(
      begin: Offset(widget.message.isUser ? 0.3 : -0.3, 0),
      end: Offset.zero,
    ).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    _fadeAnimation =
        CurvedAnimation(parent: _controller, curve: Curves.easeIn);

    _scaleAnimation = Tween<double>(begin: 0.85, end: 1.0).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));
  }

  @override
  Widget build(BuildContext context) {
    bool isUser = widget.message.isUser;
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallDevice = screenWidth < 360;
    final maxBubbleWidth = screenWidth * 0.75;

    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _offsetAnimation,
        child: ScaleTransition(
          scale: _scaleAnimation,
          alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
          child: Align(
            alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              constraints: BoxConstraints(maxWidth: maxBubbleWidth),
              margin: EdgeInsets.only(
                bottom: 10,
                left: isUser ? screenWidth * 0.15 : 0,
                right: isUser ? 0 : screenWidth * 0.15,
              ),
              padding: EdgeInsets.symmetric(
                horizontal: isSmallDevice ? 12 : 14,
                vertical: isSmallDevice ? 10 : 12,
              ),
              decoration: BoxDecoration(
                gradient: isUser
                    ? LinearGradient(
                        colors: [primaryColor, primaryColor.withOpacity(0.85)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : LinearGradient(
                        colors: [lightOrange, lightOrange.withOpacity(0.8)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(isUser ? 18 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 18),
                ),
                border: isUser
                    ? null
                    : Border.all(color: primaryColor.withOpacity(0.2), width: 1.5),
              ),
              child: Column(
                crossAxisAlignment:
                    isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.message.text,
                    style: GoogleFonts.poppins(
                      fontSize: isSmallDevice ? 13 : 14,
                      color: isUser ? Colors.black : Colors.black87,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    DateFormat('hh:mm a').format(widget.message.timestamp),
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
