import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/chat_message.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> with TickerProviderStateMixin {
  final List<ChatMessage> _messages = [];
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();
  
  bool _isTyping = false;
  bool _isAgentOnline = true;
  bool _isRecordingVoice = false;
  bool _showEmojiPicker = false;
  bool _isLiveAgentMode = false;
  int _messageCounter = 0;
  int _recordingSeconds = 0;
  Timer? _recordingTimer;
  List<QuickReply> _currentQuickReplies = ChatBot.initialQuickReplies;
  int _selectedEmojiCategory = 0;
  
  late AnimationController _typingAnimationController;
  late AnimationController _onlineStatusController;
  late AnimationController _recordingAnimationController;

  @override
  void initState() {
    super.initState();
    
    _typingAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
    
    _onlineStatusController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    
    _recordingAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
    
    // Send welcome message after a short delay
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) {
        _playMessageSound();
        _addBotMessage(ChatBot.welcomeMessage);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    _typingAnimationController.dispose();
    _onlineStatusController.dispose();
    _recordingAnimationController.dispose();
    _recordingTimer?.cancel();
    super.dispose();
  }

  void _playMessageSound() {
    HapticFeedback.lightImpact();
    // In a real app, you'd use audioplayers package to play sounds
    // AudioPlayer().play(AssetSource('sounds/message.mp3'));
  }

  void _addBotMessage(String text, {MessageType type = MessageType.text, String? orderId, String? orderStatus}) {
    setState(() {
      _messages.add(ChatMessage(
        id: 'msg_${_messageCounter++}',
        text: text,
        isUser: false,
        timestamp: DateTime.now(),
        type: type,
        orderId: orderId,
        orderStatus: orderStatus,
      ));
    });
    _playMessageSound();
    _scrollToBottom();
  }

  void _sendMessage([String? overrideText]) {
    final text = overrideText ?? _controller.text.trim();
    if (text.isEmpty) return;

    HapticFeedback.mediumImpact();

    // Check if user wants to connect to live agent
    final lowerText = text.toLowerCase();
    if (lowerText.contains('live agent') || lowerText.contains('human') || lowerText.contains('real person')) {
      _initiateAgentTransfer();
    }

    setState(() {
      _messages.add(ChatMessage(
        id: 'msg_${_messageCounter++}',
        text: text,
        isUser: true,
        timestamp: DateTime.now(),
        status: MessageStatus.sending,
      ));
      _isTyping = true;
      _showEmojiPicker = false;
    });
    
    if (overrideText == null) _controller.clear();
    _scrollToBottom();

    // Simulate message status updates
    Timer(const Duration(milliseconds: 300), () {
      if (mounted) _updateMessageStatus(_messages.length - 1, MessageStatus.sent);
    });

    Timer(const Duration(milliseconds: 800), () {
      if (mounted) _updateMessageStatus(_messages.length - 1, MessageStatus.delivered);
    });

    Timer(const Duration(milliseconds: 1200), () {
      if (mounted) _updateMessageStatus(_messages.length - 1, MessageStatus.read);
    });

    // Bot/Agent response
    final response = _isLiveAgentMode 
        ? _getLiveAgentResponse(text)
        : ChatBot.getResponse(text);
    final typingDuration = 1500 + (response.length * 8).clamp(0, 2000);
    
    Timer(Duration(milliseconds: typingDuration), () {
      if (mounted) {
        setState(() {
          _isTyping = false;
          _currentQuickReplies = ChatBot.getFollowUpReplies(text);
        });
        _addBotMessage(response);
        
        // Check if conversation is ending for satisfaction survey
        if (_shouldShowRating(text)) {
          Future.delayed(const Duration(seconds: 2), () {
            if (mounted) _showSatisfactionSurvey();
          });
        }
      }
    });
  }

  String _getLiveAgentResponse(String userMessage) {
    final responses = [
      "I understand your concern. Let me check our system for you.",
      "Thank you for providing that information. I'm looking into it right now.",
      "I can help you with that. Give me just a moment to pull up your details.",
      "I see what you mean. Let me find the best solution for you.",
      "That's a valid point. I'll make sure this gets resolved for you.",
    ];
    return responses[DateTime.now().millisecond % responses.length];
  }

  bool _shouldShowRating(String message) {
    final endPhrases = ['thank you', 'thanks', 'bye', 'goodbye', 'that\'s all', 'no more', 'done'];
    return endPhrases.any((phrase) => message.toLowerCase().contains(phrase));
  }

  void _initiateAgentTransfer() {
    Timer(const Duration(milliseconds: 500), () {
      _addBotMessage(ChatBot.transferToAgentMessage);
    });
    
    Timer(const Duration(seconds: 4), () {
      if (mounted) {
        setState(() {
          _isLiveAgentMode = true;
          _isAgentOnline = true;
        });
        _addBotMessage(ChatBot.agentJoinedMessage);
        setState(() {
          _currentQuickReplies = [
            const QuickReply(label: "📦 Share Order", message: "Let me share my order details"),
            const QuickReply(label: "📷 Send Photo", message: "I'll send a photo"),
            const QuickReply(label: "✅ Issue Resolved", message: "My issue is resolved, thank you!"),
          ];
        });
      }
    });
  }

  void _updateMessageStatus(int index, MessageStatus status) {
    if (index >= 0 && index < _messages.length && _messages[index].isUser) {
      setState(() {
        _messages[index] = _messages[index].copyWith(status: status);
      });
    }
  }

  void _scrollToBottom() {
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

  void _onQuickReplyTap(QuickReply reply) {
    HapticFeedback.selectionClick();
    _sendMessage(reply.message);
  }

  void _insertEmoji(String emoji) {
    final text = _controller.text;
    final selection = _controller.selection;
    final newText = text.replaceRange(
      selection.start,
      selection.end,
      emoji,
    );
    _controller.text = newText;
    _controller.selection = TextSelection.collapsed(
      offset: selection.start + emoji.length,
    );
  }

  void _startVoiceRecording() {
    HapticFeedback.heavyImpact();
    setState(() {
      _isRecordingVoice = true;
      _recordingSeconds = 0;
    });
    
    _recordingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() => _recordingSeconds++);
      }
    });
  }

  void _stopVoiceRecording() {
    _recordingTimer?.cancel();
    HapticFeedback.mediumImpact();
    
    final duration = '0:${_recordingSeconds.toString().padLeft(2, '0')}';
    
    setState(() {
      _isRecordingVoice = false;
      _messages.add(ChatMessage(
        id: 'msg_${_messageCounter++}',
        text: 'Voice message',
        isUser: true,
        timestamp: DateTime.now(),
        status: MessageStatus.sending,
        type: MessageType.voice,
        voiceDuration: duration,
      ));
      _isTyping = true;
    });
    
    _scrollToBottom();
    
    // Simulate status updates
    Timer(const Duration(milliseconds: 500), () {
      if (mounted) _updateMessageStatus(_messages.length - 1, MessageStatus.delivered);
    });
    
    Timer(const Duration(milliseconds: 1000), () {
      if (mounted) _updateMessageStatus(_messages.length - 1, MessageStatus.read);
    });
    
    // Bot response to voice
    Timer(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() => _isTyping = false);
        _addBotMessage("🎧 I've received your voice message! Our team will listen to it and respond shortly. In the meantime, feel free to type your concern as well.");
      }
    });
  }

  void _cancelVoiceRecording() {
    _recordingTimer?.cancel();
    setState(() {
      _isRecordingVoice = false;
      _recordingSeconds = 0;
    });
  }

  void _sendImage() {
    HapticFeedback.mediumImpact();
    
    // Simulate sending an image
    setState(() {
      _messages.add(ChatMessage(
        id: 'msg_${_messageCounter++}',
        text: 'Image',
        isUser: true,
        timestamp: DateTime.now(),
        status: MessageStatus.sending,
        type: MessageType.image,
        imageUrl: 'https://picsum.photos/300/200?random=${Random().nextInt(100)}',
      ));
      _isTyping = true;
    });
    
    _scrollToBottom();
    
    Timer(const Duration(milliseconds: 800), () {
      if (mounted) _updateMessageStatus(_messages.length - 1, MessageStatus.delivered);
    });
    
    Timer(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _isTyping = false);
        _addBotMessage("📷 Thanks for sharing the image! I can see it clearly. Let me analyze this and get back to you. Could you please describe the issue you're facing?");
      }
    });
  }

  void _linkOrder() {
    HapticFeedback.mediumImpact();
    
    // Simulate linking an order
    final orders = [
      {'id': 'ORD-2024-001', 'status': 'Delivered'},
      {'id': 'ORD-2024-002', 'status': 'Shipped'},
      {'id': 'ORD-2024-003', 'status': 'Processing'},
    ];
    
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              "Select Order to Share",
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            ...orders.map((order) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF6C63FF).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.inventory_2_outlined, color: Color(0xFF6C63FF)),
              ),
              title: Text(order['id']!, style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
              subtitle: Text(order['status']!, style: GoogleFonts.poppins(color: Colors.grey)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.pop(context);
                _sendOrderLink(order['id']!, order['status']!);
              },
            )),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _sendOrderLink(String orderId, String status) {
    setState(() {
      _messages.add(ChatMessage(
        id: 'msg_${_messageCounter++}',
        text: 'Order: $orderId',
        isUser: true,
        timestamp: DateTime.now(),
        status: MessageStatus.sending,
        type: MessageType.orderLink,
        orderId: orderId,
        orderStatus: status,
      ));
      _isTyping = true;
    });
    
    _scrollToBottom();
    
    Timer(const Duration(milliseconds: 500), () {
      if (mounted) _updateMessageStatus(_messages.length - 1, MessageStatus.delivered);
    });
    
    Timer(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _isTyping = false);
        _addBotMessage("📦 I can see your order $orderId (Status: $status). Let me pull up the details...\n\n✅ Order placed: Jan 5, 2024\n📍 Current location: Local delivery hub\n🚚 Expected delivery: Jan 8, 2024\n\nHow can I help you with this order?");
      }
    });
  }

  void _showSatisfactionSurvey() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => _SatisfactionSurveyDialog(
        onSubmit: (rating, feedback) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Thank you for your feedback! ⭐ $rating/5"),
              backgroundColor: const Color(0xFF6C63FF),
            ),
          );
        },
        onSkip: () => Navigator.pop(context),
      ),
    );
  }

  String _formatTime(DateTime time) {
    final hour = time.hour;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    final hour12 = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '$hour12:$minute $period';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildInfoBanner(),
          Expanded(
            child: GestureDetector(
              onTap: () {
                _focusNode.unfocus();
                setState(() => _showEmojiPicker = false);
              },
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                itemCount: _messages.length + (_isTyping ? 1 : 0),
                itemBuilder: (context, index) {
                  if (_isTyping && index == _messages.length) {
                    return _buildTypingIndicator();
                  }
                  return _buildMessageBubble(_messages[index], index);
                },
              ),
            ),
          ),
          if (!_isRecordingVoice) _buildQuickReplies(),
          if (_isRecordingVoice) _buildVoiceRecordingUI(),
          if (_showEmojiPicker) _buildEmojiPicker(),
          _buildInputArea(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      shadowColor: Colors.black12,
      surfaceTintColor: Colors.transparent,
      leading: IconButton(
        icon: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.arrow_back_ios_new, size: 16),
        ),
        onPressed: () {
          if (_messages.length > 3) {
            _showSatisfactionSurvey();
          } else {
            Navigator.pop(context);
          }
        },
      ),
      title: Row(
        children: [
          Stack(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: _isLiveAgentMode 
                        ? [const Color(0xFF4CAF50), const Color(0xFF2E7D32)]
                        : [const Color(0xFF6C63FF), const Color(0xFF4158D0)],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: (_isLiveAgentMode ? const Color(0xFF4CAF50) : const Color(0xFF6C63FF)).withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(
                  _isLiveAgentMode ? Icons.person : Icons.support_agent_rounded, 
                  color: Colors.white, 
                  size: 24,
                ),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: AnimatedBuilder(
                  animation: _onlineStatusController,
                  builder: (context, child) {
                    return Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: _isAgentOnline ? Colors.green : Colors.grey,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                        boxShadow: _isAgentOnline ? [
                          BoxShadow(
                            color: Colors.green.withOpacity(0.3 + _onlineStatusController.value * 0.3),
                            blurRadius: 6,
                            spreadRadius: 1,
                          ),
                        ] : null,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isLiveAgentMode ? "Priya - Support Agent" : "Shoply Support",
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: const Color(0xFF1A1D26),
                  ),
                ),
                Row(
                  children: [
                    Text(
                      _isAgentOnline ? "Online" : "Away",
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: _isAgentOnline ? Colors.green : Colors.grey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (_isAgentOnline && !_isLiveAgentMode) ...[
                      Text(
                        " • Usually replies instantly",
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                    if (_isLiveAgentMode) ...[
                      Text(
                        " • Live Agent",
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: const Color(0xFF4CAF50),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: Icon(Icons.more_vert, color: Colors.grey.shade700),
          onPressed: () => _showOptionsMenu(context),
        ),
      ],
    );
  }

  void _showOptionsMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            _buildMenuItem(Icons.star_outline, "Rate this chat", () {
              Navigator.pop(context);
              _showSatisfactionSurvey();
            }),
            _buildMenuItem(Icons.email_outlined, "Email Transcript", () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Transcript sent to your email")),
              );
            }),
            _buildMenuItem(Icons.delete_outline, "Clear Chat", () {
              Navigator.pop(context);
              setState(() {
                _messages.clear();
                _isLiveAgentMode = false;
                _currentQuickReplies = ChatBot.initialQuickReplies;
              });
              Future.delayed(const Duration(milliseconds: 300), () {
                _addBotMessage(ChatBot.welcomeMessage);
              });
            }),
            _buildMenuItem(Icons.call_outlined, "Call Support", () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Calling support at 1800-123-4567")),
              );
            }),
            if (!_isLiveAgentMode)
              _buildMenuItem(Icons.person_outline, "Connect to Agent", () {
                Navigator.pop(context);
                _sendMessage("Connect me to a live agent");
              }),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String label, VoidCallback onTap) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFF6C63FF).withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: const Color(0xFF6C63FF)),
      ),
      title: Text(
        label,
        style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
      ),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      onTap: onTap,
    );
  }

  Widget _buildInfoBanner() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            (_isLiveAgentMode ? const Color(0xFF4CAF50) : const Color(0xFF6C63FF)).withOpacity(0.1),
            (_isLiveAgentMode ? const Color(0xFF2E7D32) : const Color(0xFF4158D0)).withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: (_isLiveAgentMode ? const Color(0xFF4CAF50) : const Color(0xFF6C63FF)).withOpacity(0.2),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              _isLiveAgentMode ? Icons.verified_user_outlined : Icons.lock_outline,
              color: _isLiveAgentMode ? const Color(0xFF4CAF50) : const Color(0xFF6C63FF),
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _isLiveAgentMode 
                  ? "You're now chatting with a live support agent."
                  : "Messages are encrypted. Your privacy is protected.",
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: Colors.grey.shade700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message, int index) {
    final isUser = message.isUser;
    final showTimestamp = index == 0 ||
        _messages[index].timestamp.difference(_messages[index - 1].timestamp).inMinutes > 5 ||
        _messages[index].isUser != _messages[index - 1].isUser;

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Column(
        children: [
          if (showTimestamp)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                _formatTime(message.timestamp),
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: Colors.grey.shade500,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          Row(
            mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (!isUser) ...[ 
                Container(
                  width: 32,
                  height: 32,
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: _isLiveAgentMode 
                          ? [const Color(0xFF4CAF50), const Color(0xFF2E7D32)]
                          : [const Color(0xFF6C63FF), const Color(0xFF4158D0)],
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    _isLiveAgentMode ? Icons.person : Icons.support_agent_rounded, 
                    color: Colors.white, 
                    size: 18,
                  ),
                ),
              ],
              Flexible(
                child: _buildMessageContent(message),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMessageContent(ChatMessage message) {
    switch (message.type) {
      case MessageType.image:
        return _buildImageMessage(message);
      case MessageType.voice:
        return _buildVoiceMessage(message);
      case MessageType.orderLink:
        return _buildOrderLinkMessage(message);
      default:
        return _buildTextMessage(message);
    }
  }

  Widget _buildTextMessage(ChatMessage message) {
    final isUser = message.isUser;
    
    return Container(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.72,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: isUser
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF6C63FF), Color(0xFF4158D0)],
              )
            : null,
        color: isUser ? null : Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(20),
          topRight: const Radius.circular(20),
          bottomLeft: Radius.circular(isUser ? 20 : 6),
          bottomRight: Radius.circular(isUser ? 6 : 20),
        ),
        boxShadow: [
          BoxShadow(
            color: isUser 
                ? const Color(0xFF6C63FF).withOpacity(0.3)
                : Colors.black.withOpacity(0.05),
            blurRadius: isUser ? 12 : 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            message.text,
            style: GoogleFonts.poppins(
              color: isUser ? Colors.white : const Color(0xFF1A1D26),
              fontSize: 14,
              height: 1.4,
            ),
          ),
          if (isUser) ...[
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  _formatTime(message.timestamp),
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: Colors.white.withOpacity(0.7),
                  ),
                ),
                const SizedBox(width: 4),
                _buildStatusIcon(message.status),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildImageMessage(ChatMessage message) {
    final isUser = message.isUser;
    
    return Container(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.65,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            Image.network(
              message.imageUrl!,
              height: 180,
              width: double.infinity,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Container(
                  height: 180,
                  color: Colors.grey.shade200,
                  child: const Center(child: CircularProgressIndicator()),
                );
              },
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [Colors.black.withOpacity(0.7), Colors.transparent],
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      _formatTime(message.timestamp),
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        color: Colors.white,
                      ),
                    ),
                    if (isUser) ...[
                      const SizedBox(width: 4),
                      _buildStatusIcon(message.status),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVoiceMessage(ChatMessage message) {
    final isUser = message.isUser;
    
    return Container(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.65,
      ),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: isUser
            ? const LinearGradient(
                colors: [Color(0xFF6C63FF), Color(0xFF4158D0)],
              )
            : null,
        color: isUser ? null : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isUser ? Colors.white.withOpacity(0.2) : const Color(0xFF6C63FF).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.play_arrow_rounded,
              color: isUser ? Colors.white : const Color(0xFF6C63FF),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Waveform visualization
                Row(
                  children: List.generate(20, (index) {
                    final height = 4.0 + Random(index).nextDouble() * 16;
                    return Container(
                      width: 3,
                      height: height,
                      margin: const EdgeInsets.symmetric(horizontal: 1),
                      decoration: BoxDecoration(
                        color: isUser ? Colors.white.withOpacity(0.7) : const Color(0xFF6C63FF).withOpacity(0.5),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 4),
                Text(
                  message.voiceDuration ?? '0:00',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: isUser ? Colors.white.withOpacity(0.7) : Colors.grey,
                  ),
                ),
              ],
            ),
          ),
          if (isUser) ...[
            const SizedBox(width: 8),
            _buildStatusIcon(message.status),
          ],
        ],
      ),
    );
  }

  Widget _buildOrderLinkMessage(ChatMessage message) {
    final isUser = message.isUser;
    
    return Container(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.72,
      ),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: isUser
            ? const LinearGradient(
                colors: [Color(0xFF6C63FF), Color(0xFF4158D0)],
              )
            : null,
        color: isUser ? null : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isUser ? Colors.white.withOpacity(0.2) : const Color(0xFF6C63FF).withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.inventory_2_outlined,
              color: isUser ? Colors.white : const Color(0xFF6C63FF),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message.orderId ?? 'Order',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    color: isUser ? Colors.white : const Color(0xFF1A1D26),
                  ),
                ),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: _getStatusColor(message.orderStatus).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        message.orderStatus ?? 'Unknown',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: _getStatusColor(message.orderStatus),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (isUser) ...[
            const SizedBox(width: 8),
            _buildStatusIcon(message.status),
          ],
        ],
      ),
    );
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'delivered':
        return Colors.green;
      case 'shipped':
        return Colors.blue;
      case 'processing':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  Widget _buildStatusIcon(MessageStatus status) {
    IconData icon;
    Color color;
    
    switch (status) {
      case MessageStatus.sending:
        icon = Icons.access_time;
        color = Colors.white.withOpacity(0.5);
        break;
      case MessageStatus.sent:
        icon = Icons.check;
        color = Colors.white.withOpacity(0.7);
        break;
      case MessageStatus.delivered:
        icon = Icons.done_all;
        color = Colors.white.withOpacity(0.7);
        break;
      case MessageStatus.read:
        icon = Icons.done_all;
        color = Colors.lightBlueAccent;
        break;
    }
    
    return Icon(icon, size: 14, color: color);
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: _isLiveAgentMode 
                    ? [const Color(0xFF4CAF50), const Color(0xFF2E7D32)]
                    : [const Color(0xFF6C63FF), const Color(0xFF4158D0)],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              _isLiveAgentMode ? Icons.person : Icons.support_agent_rounded, 
              color: Colors.white, 
              size: 18,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
                bottomLeft: Radius.circular(6),
                bottomRight: Radius.circular(20),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(3, (index) {
                return AnimatedBuilder(
                  animation: _typingAnimationController,
                  builder: (context, child) {
                    final offset = (index * 0.2);
                    final animValue = ((_typingAnimationController.value + offset) % 1.0);
                    final bounce = (animValue < 0.5)
                        ? animValue * 2
                        : 2 - (animValue * 2);
                    
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      child: Transform.translate(
                        offset: Offset(0, -4 * bounce),
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: Color.lerp(
                              Colors.grey.shade300,
                              _isLiveAgentMode ? const Color(0xFF4CAF50) : const Color(0xFF6C63FF),
                              bounce,
                            ),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    );
                  },
                );
              }),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            _isLiveAgentMode ? "Priya is typing..." : "typing...",
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: Colors.grey.shade500,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickReplies() {
    if (_messages.isEmpty || _isTyping) return const SizedBox.shrink();
    
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: _currentQuickReplies.map((reply) {
            return Padding(
              padding: const EdgeInsets.only(right: 10),
              child: GestureDetector(
                onTap: () => _onQuickReplyTap(reply),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFF6C63FF).withOpacity(0.3),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    reply.label,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: const Color(0xFF6C63FF),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildVoiceRecordingUI() {
    return AnimatedBuilder(
      animation: _recordingAnimationController,
      builder: (context, child) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.red.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.red.withOpacity(0.3 + _recordingAnimationController.value * 0.2),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.5 + _recordingAnimationController.value * 0.5),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Recording... ${_recordingSeconds ~/ 60}:${(_recordingSeconds % 60).toString().padLeft(2, '0')}',
                style: GoogleFonts.poppins(
                  color: Colors.red.shade700,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: _cancelVoiceRecording,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, size: 20, color: Colors.grey),
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: _stopVoiceRecording,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.send, size: 20, color: Colors.white),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmojiPicker() {
    return Container(
      height: 280,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        children: [
          // Category tabs
          Container(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: EmojiCategory.categories.length,
              itemBuilder: (context, index) {
                final category = EmojiCategory.categories[index];
                final isSelected = _selectedEmojiCategory == index;
                return GestureDetector(
                  onTap: () => setState(() => _selectedEmojiCategory = index),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFF6C63FF).withOpacity(0.1) : Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(
                      category.icon,
                      color: isSelected ? const Color(0xFF6C63FF) : Colors.grey,
                      size: 22,
                    ),
                  ),
                );
              },
            ),
          ),
          // Emoji grid
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(8),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 8,
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
              ),
              itemCount: EmojiCategory.categories[_selectedEmojiCategory].emojis.length,
              itemBuilder: (context, index) {
                final emoji = EmojiCategory.categories[_selectedEmojiCategory].emojis[index];
                return GestureDetector(
                  onTap: () => _insertEmoji(emoji),
                  child: Center(
                    child: Text(
                      emoji,
                      style: const TextStyle(fontSize: 24),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: EdgeInsets.fromLTRB(16, 12, 16, MediaQuery.of(context).padding.bottom + 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        children: [
          // Attachment button with options
          GestureDetector(
            onTap: () => _showAttachmentOptions(),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(Icons.add, color: Colors.grey.shade600, size: 22),
            ),
          ),
          const SizedBox(width: 8),
          // Emoji button
          GestureDetector(
            onTap: () {
              setState(() {
                _showEmojiPicker = !_showEmojiPicker;
                if (_showEmojiPicker) _focusNode.unfocus();
              });
            },
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: _showEmojiPicker ? const Color(0xFF6C63FF).withOpacity(0.1) : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                Icons.emoji_emotions_outlined, 
                color: _showEmojiPicker ? const Color(0xFF6C63FF) : Colors.grey.shade600, 
                size: 22,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F7FB),
                borderRadius: BorderRadius.circular(24),
              ),
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                textCapitalization: TextCapitalization.sentences,
                style: GoogleFonts.poppins(fontSize: 14),
                decoration: InputDecoration(
                  hintText: "Type your message...",
                  hintStyle: GoogleFonts.poppins(
                    color: Colors.grey.shade400,
                    fontSize: 14,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onTap: () {
                  if (_showEmojiPicker) {
                    setState(() => _showEmojiPicker = false);
                  }
                },
                onSubmitted: (_) => _sendMessage(),
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Send or Voice button
          GestureDetector(
            onTap: _controller.text.trim().isNotEmpty ? _sendMessage : null,
            onLongPress: _controller.text.trim().isEmpty ? _startVoiceRecording : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF6C63FF), Color(0xFF4158D0)],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6C63FF).withOpacity(0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                _controller.text.trim().isNotEmpty ? Icons.send_rounded : Icons.mic_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAttachmentOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildAttachmentOption(
                  icon: Icons.camera_alt,
                  label: "Camera",
                  color: Colors.pink,
                  onTap: () {
                    Navigator.pop(context);
                    _sendImage();
                  },
                ),
                _buildAttachmentOption(
                  icon: Icons.photo_library,
                  label: "Gallery",
                  color: Colors.purple,
                  onTap: () {
                    Navigator.pop(context);
                    _sendImage();
                  },
                ),
                _buildAttachmentOption(
                  icon: Icons.inventory_2,
                  label: "Order",
                  color: Colors.orange,
                  onTap: () {
                    Navigator.pop(context);
                    _linkOrder();
                  },
                ),
                _buildAttachmentOption(
                  icon: Icons.mic,
                  label: "Voice",
                  color: Colors.blue,
                  onTap: () {
                    Navigator.pop(context);
                    _startVoiceRecording();
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildAttachmentOption({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: Colors.grey.shade700,
            ),
          ),
        ],
      ),
    );
  }
}

// Satisfaction Survey Dialog
class _SatisfactionSurveyDialog extends StatefulWidget {
  final Function(int rating, String feedback) onSubmit;
  final VoidCallback onSkip;

  const _SatisfactionSurveyDialog({
    required this.onSubmit,
    required this.onSkip,
  });

  @override
  State<_SatisfactionSurveyDialog> createState() => _SatisfactionSurveyDialogState();
}

class _SatisfactionSurveyDialogState extends State<_SatisfactionSurveyDialog> {
  int _rating = 0;
  final _feedbackController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF6C63FF), Color(0xFF4158D0)],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.star_rounded, color: Colors.white, size: 32),
            ),
            const SizedBox(height: 20),
            Text(
              "Rate Your Experience",
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "How was your chat experience?",
              style: GoogleFonts.poppins(
                color: Colors.grey,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 24),
            // Star rating
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                return GestureDetector(
                  onTap: () => setState(() => _rating = index + 1),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Icon(
                      index < _rating ? Icons.star_rounded : Icons.star_border_rounded,
                      color: index < _rating ? Colors.amber : Colors.grey.shade300,
                      size: 40,
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 20),
            // Feedback text field
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: TextField(
                controller: _feedbackController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: "Share your feedback (optional)",
                  hintStyle: GoogleFonts.poppins(color: Colors.grey),
                  border: InputBorder.none,
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Buttons
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: widget.onSkip,
                    child: Text(
                      "Skip",
                      style: GoogleFonts.poppins(
                        color: Colors.grey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: _rating > 0 
                        ? () => widget.onSubmit(_rating, _feedbackController.text)
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6C63FF),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      disabledBackgroundColor: Colors.grey.shade300,
                    ),
                    child: Text(
                      "Submit",
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
