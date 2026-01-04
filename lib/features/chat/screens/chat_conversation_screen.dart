import 'package:flutter/material.dart';
import '../../../core/services/database_service.dart';
import '../../../core/models/message_model.dart';

class ChatConversationScreen extends StatefulWidget {
  final String chatId;
  final String participantName;
  final String? participantAvatar;
  final bool isVerifiedMentor;

  const ChatConversationScreen({
    super.key,
    required this.chatId,
    required this.participantName,
    this.participantAvatar,
    this.isVerifiedMentor = false,
  });

  @override
  State<ChatConversationScreen> createState() => _ChatConversationScreenState();
}

class _ChatConversationScreenState extends State<ChatConversationScreen> {
  final _messageController = TextEditingController();
  final _databaseService = DatabaseService();
  final String _currentUserId =
      'current_user_id'; // Replace with actual current user ID
  final String _currentUserName =
      'You'; // Replace with actual current user name
  final ScrollController _scrollController = ScrollController();
  bool _isSending = false;

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.trim().isEmpty) {
      return;
    }

    setState(() => _isSending = true);

    try {
      final text = _messageController.text.trim();
      _messageController.clear();

      await _databaseService.sendMessage(
        chatId: widget.chatId,
        senderId: _currentUserId,
        senderName: _currentUserName,
        text: text,
        recipientUserId:
            'recipient_user_id', // Replace with actual recipient ID
        participantAvatar: widget.participantAvatar,
        isVerifiedMentor: widget.isVerifiedMentor,
      );

      // Scroll to bottom after message is sent
      Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
      // Restore the message if sending failed
      _messageController.text = _messageController.text;
    } finally {
      setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF002147)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            // Avatar
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFF5F7F8),
                border: Border.all(
                  color: widget.isVerifiedMentor
                      ? const Color(0xFF10b981)
                      : Colors.transparent,
                  width: 2,
                ),
              ),
              child: widget.participantAvatar != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.network(
                        widget.participantAvatar!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Center(
                            child: Icon(
                              Icons.person,
                              size: 20,
                              color: Color(0xFF999999),
                            ),
                          );
                        },
                      ),
                    )
                  : const Center(
                      child: Icon(
                        Icons.person,
                        size: 20,
                        color: Color(0xFF999999),
                      ),
                    ),
            ),

            const SizedBox(width: 12),

            // Name and Status
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Text(
                      widget.participantName,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF002147),
                      ),
                    ),
                    if (widget.isVerifiedMentor)
                      const Padding(
                        padding: EdgeInsets.only(left: 6),
                        child: Icon(
                          Icons.verified,
                          size: 14,
                          color: Color(0xFF10b981),
                        ),
                      ),
                  ],
                ),
                Text(
                  'Online',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: const Color(0xFF10b981),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
        centerTitle: false,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFE8ECEF), height: 1),
        ),
      ),
      body: Column(
        children: [
          // Messages Area
          Expanded(
            child: StreamBuilder<List<MessageModel>>(
              stream: _databaseService.getMessages(widget.chatId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                    child: CircularProgressIndicator(
                      color: theme.colorScheme.primary,
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                final messages = snapshot.data ?? [];

                // Auto-scroll to bottom when new messages arrive
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  _scrollToBottom();
                });

                return messages.isEmpty
                    ? Center(
                        child: Text(
                          'Start a conversation',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: const Color(0xFF999999),
                          ),
                        ),
                      )
                    : ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        itemCount: messages.length,
                        itemBuilder: (context, index) {
                          return _buildMessageBubble(
                            context,
                            messages[index],
                            theme,
                          );
                        },
                      );
              },
            ),
          ),

          // Input Bar
          Container(
            color: Colors.white,
            padding: EdgeInsets.fromLTRB(
              16,
              12,
              16,
              12 + MediaQuery.of(context).viewInsets.bottom,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F7F8),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: const Color(0xFFE8ECEF),
                        width: 1,
                      ),
                    ),
                    child: TextField(
                      controller: _messageController,
                      enabled: !_isSending,
                      decoration: InputDecoration(
                        hintText: 'Type a message...',
                        hintStyle: const TextStyle(
                          color: Color(0xFF999999),
                          fontSize: 14,
                          fontFamily: 'Inter',
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                      maxLines: null,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _isSending ? null : _sendMessage(),
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                // Send Button
                GestureDetector(
                  onTap: _isSending || _messageController.text.trim().isEmpty
                      ? null
                      : _sendMessage,
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color:
                          _isSending || _messageController.text.trim().isEmpty
                          ? const Color(0xFF002147).withOpacity(0.5)
                          : const Color(0xFF002147),
                    ),
                    child: _isSending
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.send, color: Colors.white, size: 20),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(
    BuildContext context,
    MessageModel message,
    ThemeData theme,
  ) {
    final isMyMessage = message.senderId == _currentUserId;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: isMyMessage
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        children: [
          if (!isMyMessage)
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFF5F7F8),
              ),
              child: const Center(
                child: Icon(Icons.person, size: 16, color: Color(0xFF999999)),
              ),
            ),
          if (!isMyMessage) const SizedBox(width: 8),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isMyMessage
                    ? const Color(0xFF002147)
                    : const Color(0xFFF5F7F8),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message.text,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: isMyMessage
                          ? Colors.white
                          : const Color(0xFF333333),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatMessageTime(message.timestamp),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: isMyMessage
                          ? Colors.white.withOpacity(0.7)
                          : const Color(0xFF999999),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (isMyMessage) const SizedBox(width: 8),
          if (isMyMessage)
            Container(
              width: 28,
              height: 28,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF002147),
              ),
              child: const Center(
                child: Icon(Icons.check_circle, size: 16, color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }

  String _formatMessageTime(DateTime dateTime) {
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
