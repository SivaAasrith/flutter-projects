import 'package:flutter/material.dart';

enum MessageStatus { sending, sent, delivered, read }
enum MessageType { text, image, voice, orderLink }

class ChatMessage {
  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final MessageStatus status;
  final MessageType type;
  final String? imageUrl;
  final String? voiceDuration;
  final String? orderId;
  final String? orderStatus;

  ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.status = MessageStatus.sent,
    this.type = MessageType.text,
    this.imageUrl,
    this.voiceDuration,
    this.orderId,
    this.orderStatus,
  });

  ChatMessage copyWith({
    String? id,
    String? text,
    bool? isUser,
    DateTime? timestamp,
    MessageStatus? status,
    MessageType? type,
    String? imageUrl,
    String? voiceDuration,
    String? orderId,
    String? orderStatus,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      text: text ?? this.text,
      isUser: isUser ?? this.isUser,
      timestamp: timestamp ?? this.timestamp,
      status: status ?? this.status,
      type: type ?? this.type,
      imageUrl: imageUrl ?? this.imageUrl,
      voiceDuration: voiceDuration ?? this.voiceDuration,
      orderId: orderId ?? this.orderId,
      orderStatus: orderStatus ?? this.orderStatus,
    );
  }
}

class QuickReply {
  final String label;
  final String message;
  final IconData? icon;

  const QuickReply({
    required this.label,
    required this.message,
    this.icon,
  });
}

// Smart response system with context awareness
class ChatBot {
  static final Map<List<String>, List<String>> _contextResponses = {
    // Order related
    ['order', 'orders', 'purchase', 'bought', 'buy']: [
      "I can help you with your orders! 📦 Would you like to:\n• Track your current order\n• View order history\n• Report an issue with an order",
      "Let me assist you with your order. You can track orders by going to Profile > Order History. What would you like to know?",
    ],
    // Delivery related
    ['delivery', 'deliver', 'shipping', 'ship', 'arrived', 'arriving', 'track', 'tracking']: [
      "📍 For delivery tracking, here's what I can tell you:\n• Standard delivery: 3-5 business days\n• Express delivery: 1-2 business days\n\nYou can track your order in real-time from Profile > Order History!",
      "I understand you're asking about delivery. Our delivery partners ensure safe and timely delivery. Is there a specific order you'd like to track?",
    ],
    // Return/Refund related
    ['return', 'refund', 'exchange', 'replace', 'replacement', 'damaged', 'wrong', 'defective']: [
      "I'm sorry to hear about the issue! 😔 Our return policy:\n• 7 days return window from delivery\n• Free pickup for returns\n• Refund within 3-5 business days\n\nWould you like me to guide you through the return process?",
      "We're here to help with returns! Simply go to your Order History, select the order, and tap 'Return/Replace'. What issue are you facing?",
    ],
    // Payment related
    ['payment', 'pay', 'paid', 'card', 'upi', 'wallet', 'transaction', 'failed', 'charge', 'charged']: [
      "💳 For payment queries:\n• We accept UPI, Cards, Wallets, and COD\n• Failed payments are auto-refunded in 5-7 days\n• Contact billing@shoply.com for transaction issues\n\nWhat specific payment help do you need?",
      "I can help with payment issues! If your payment failed but amount was deducted, don't worry - it'll be refunded automatically. Would you like more details?",
    ],
    // Discount/Offers
    ['discount', 'offer', 'coupon', 'code', 'promo', 'sale', 'deal', 'promocode']: [
      "🎉 Great news! Here are your available offers:\n• SHOPLY20 - 20% off (up to ₹200)\n• FIRST50 - 50% off on first order\n• FREE delivery on orders above ₹499!\n\nWant me to help you apply a code?",
      "Looking for deals? Check the 'Offers' section in the app for exclusive coupons! Currently, SHOPLY20 gives you 20% off! 🛍️",
    ],
    // Product related
    ['product', 'item', 'size', 'color', 'stock', 'available', 'availability', 'when']: [
      "I'd be happy to help with product information! 📱 What would you like to know:\n• Size guide\n• Color availability\n• Stock status\n• Product specifications",
      "Looking for product details? You can find size charts, color options, and specifications on each product page. Which product are you interested in?",
    ],
    // Account related
    ['account', 'profile', 'password', 'email', 'phone', 'login', 'logout', 'delete']: [
      "🔐 For account-related queries:\n• Update profile: Go to Profile > Edit Profile\n• Change password: Profile > Settings > Security\n• Need help logging in? I can guide you!\n\nWhat would you like to do?",
      "I can help with your account! Your profile settings are in the Profile section. What specifically do you need help with?",
    ],
    // Greetings
    ['hi', 'hello', 'hey', 'good morning', 'good afternoon', 'good evening', 'hii', 'hiii']: [
      "Hello! 👋 Welcome to Shoply Support! I'm your virtual assistant and I'm here to help you with:\n• Orders & Tracking\n• Returns & Refunds\n• Payments\n• Product Info\n\nHow can I assist you today?",
      "Hey there! 😊 Great to see you! I'm here to make your shopping experience smooth. What can I help you with?",
    ],
    // Thanks
    ['thank', 'thanks', 'thankyou', 'thank you', 'thx', 'appreciated']: [
      "You're most welcome! 😊 It was my pleasure helping you. Is there anything else I can assist you with?",
      "Happy to help! 🙌 Don't hesitate to reach out if you need anything else. Have a great day!",
    ],
    // Cancel
    ['cancel', 'cancelled', 'cancellation']: [
      "To cancel an order:\n1. Go to Profile > Order History\n2. Select the order\n3. Tap 'Cancel Order'\n\n⚠️ Note: Orders can only be cancelled before shipping. Would you like help with a specific order?",
      "I understand you want to cancel. If your order hasn't shipped yet, you can cancel it from Order History. Need help with the process?",
    ],
    // Help
    ['help', 'support', 'assist', 'issue', 'problem', 'not working', 'error']: [
      "I'm here to help! 🤝 Please tell me more about what you're experiencing, and I'll do my best to resolve it. You can also describe the issue in detail.",
      "Don't worry, we'll figure this out together! 💪 Could you please describe the issue you're facing?",
    ],
    // Human agent
    ['human', 'agent', 'real person', 'talk to someone', 'live agent', 'representative', 'speak']: [
      "I understand you'd like to speak with a human agent. 👤 Let me connect you to our support team. Please wait a moment...",
      "Of course! I'll transfer you to a live support agent. They typically respond within 2-3 minutes. Please hold on...",
    ],
    // Image/Photo related
    ['photo', 'image', 'picture', 'screenshot', 'send image', 'attach']: [
      "📷 You can share images with me! Just tap the camera icon to send a photo of the issue. This helps us understand your concern better.",
      "Sure, please share the image using the camera button below. I'll review it and assist you accordingly!",
    ],
  };

  static final List<String> _defaultResponses = [
    "I understand. Could you please provide more details so I can assist you better? 🤔",
    "Thanks for reaching out! Let me look into that for you. Could you be more specific?",
    "I'm here to help! Feel free to ask about orders, payments, delivery, returns, or anything else!",
    "That's a great question! Let me find the best answer for you. Can you tell me more?",
    "I want to make sure I help you correctly. Could you elaborate a bit more?",
  ];

  static final List<QuickReply> initialQuickReplies = [
    const QuickReply(label: "📦 Track Order", message: "I want to track my order"),
    const QuickReply(label: "🔄 Return Item", message: "I want to return an item"),
    const QuickReply(label: "💳 Payment Issue", message: "I have a payment issue"),
    const QuickReply(label: "🎁 Offers", message: "Show me available offers"),
    const QuickReply(label: "👤 Live Agent", message: "Connect me to a live agent"),
  ];

  static final List<QuickReply> orderQuickReplies = [
    const QuickReply(label: "📍 Track Order", message: "How do I track my order?"),
    const QuickReply(label: "❌ Cancel Order", message: "I want to cancel my order"),
    const QuickReply(label: "📦 Not Received", message: "I haven't received my order"),
    const QuickReply(label: "🔗 Link Order", message: "Let me share my order details"),
  ];

  static final List<QuickReply> returnQuickReplies = [
    const QuickReply(label: "🔄 Start Return", message: "How do I start a return?"),
    const QuickReply(label: "💰 Refund Status", message: "Where is my refund?"),
    const QuickReply(label: "🔁 Exchange", message: "Can I exchange my item?"),
    const QuickReply(label: "📷 Share Photo", message: "I want to share a photo of the issue"),
  ];

  static final List<QuickReply> agentQuickReplies = [
    const QuickReply(label: "⏳ Wait for Agent", message: "I'll wait for the agent"),
    const QuickReply(label: "🤖 Continue with Bot", message: "Continue chatting with bot"),
    const QuickReply(label: "📞 Call Instead", message: "I prefer to call"),
  ];

  static String getResponse(String userMessage) {
    final lowerMessage = userMessage.toLowerCase();
    
    for (var entry in _contextResponses.entries) {
      for (var keyword in entry.key) {
        if (lowerMessage.contains(keyword)) {
          final responses = entry.value;
          return responses[DateTime.now().millisecond % responses.length];
        }
      }
    }
    
    // Return a random default response if no keywords match
    return _defaultResponses[DateTime.now().millisecond % _defaultResponses.length];
  }

  static List<QuickReply> getFollowUpReplies(String userMessage) {
    final lowerMessage = userMessage.toLowerCase();
    
    if (lowerMessage.contains('order') || lowerMessage.contains('track') || lowerMessage.contains('delivery')) {
      return orderQuickReplies;
    }
    if (lowerMessage.contains('return') || lowerMessage.contains('refund') || lowerMessage.contains('exchange')) {
      return returnQuickReplies;
    }
    if (lowerMessage.contains('agent') || lowerMessage.contains('human') || lowerMessage.contains('live')) {
      return agentQuickReplies;
    }
    
    return initialQuickReplies;
  }

  static String get welcomeMessage => 
    "Hello! 👋 I'm Shoply's AI Assistant. I'm here to help you with orders, payments, returns, and more!\n\nHow can I assist you today?";
    
  static String get transferToAgentMessage =>
    "🔄 Connecting you to a live agent...\n\nEstimated wait time: 2-3 minutes\nYou are #1 in queue\n\nA support representative will join this chat shortly.";
    
  static String get agentJoinedMessage =>
    "👋 Hi! I'm Priya from Shoply Support. I've reviewed your conversation with our AI assistant. How can I help you today?";
}

// Emoji categories for the emoji picker
class EmojiCategory {
  final String name;
  final IconData icon;
  final List<String> emojis;

  const EmojiCategory({
    required this.name,
    required this.icon,
    required this.emojis,
  });

  static const List<EmojiCategory> categories = [
    EmojiCategory(
      name: 'Smileys',
      icon: Icons.emoji_emotions_outlined,
      emojis: ['😀', '😃', '😄', '😁', '😅', '😂', '🤣', '😊', '😇', '🙂', '😉', '😌', '😍', '🥰', '😘', '😗', '😙', '😚', '😋', '😛', '😜', '🤪', '😝', '🤑', '🤗', '🤭', '🤫', '🤔', '🤐', '🤨', '😐', '😑', '😶', '😏', '😒', '🙄', '😬', '🤥', '😌', '😔', '😪', '🤤', '😴', '😷', '🤒', '🤕', '🤢', '🤮', '🤧', '🥵', '🥶', '🥴', '😵', '🤯', '🤠', '🥳', '😎', '🤓', '🧐'],
    ),
    EmojiCategory(
      name: 'Gestures',
      icon: Icons.waving_hand_outlined,
      emojis: ['👋', '🤚', '🖐️', '✋', '🖖', '👌', '🤌', '🤏', '✌️', '🤞', '🤟', '🤘', '🤙', '👈', '👉', '👆', '🖕', '👇', '☝️', '👍', '👎', '✊', '👊', '🤛', '🤜', '👏', '🙌', '👐', '🤲', '🤝', '🙏', '✍️', '💅', '🤳', '💪', '🦾', '🦿', '🦵', '🦶', '👂', '🦻', '👃', '🧠', '🫀', '🫁', '🦷', '🦴', '👀', '👁️', '👅', '👄'],
    ),
    EmojiCategory(
      name: 'Hearts',
      icon: Icons.favorite_border,
      emojis: ['❤️', '🧡', '💛', '💚', '💙', '💜', '🖤', '🤍', '🤎', '💔', '❣️', '💕', '💞', '💓', '💗', '💖', '💘', '💝', '💟', '♥️', '💌', '💋', '👄', '🫶', '🥹'],
    ),
    EmojiCategory(
      name: 'Shopping',
      icon: Icons.shopping_bag_outlined,
      emojis: ['🛍️', '🛒', '🎁', '📦', '💳', '💰', '💵', '💴', '💶', '💷', '💸', '🏷️', '🎫', '🧾', '📱', '💻', '⌚', '👕', '👗', '👟', '👠', '👜', '👝', '🎒', '👓', '🕶️', '💍', '💎', '✨', '🌟', '⭐', '🔥', '💯', '✅', '❌'],
    ),
    EmojiCategory(
      name: 'Objects',
      icon: Icons.lightbulb_outline,
      emojis: ['📱', '💻', '🖥️', '🖨️', '⌨️', '🖱️', '💿', '📀', '📷', '📹', '🎥', '📞', '☎️', '📺', '📻', '🎙️', '🎚️', '🎛️', '⏱️', '⏲️', '⏰', '🕰️', '📡', '🔋', '🔌', '💡', '🔦', '🕯️', '📔', '📕', '📖', '📗', '📘', '📙', '📚', '📓', '📒', '📃', '📜', '📰', '📑', '🔖', '🏷️', '💰'],
    ),
  ];
}
