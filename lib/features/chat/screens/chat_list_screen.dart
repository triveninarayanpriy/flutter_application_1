import 'package:flutter/material.dart';
import '../../../core/services/database_service.dart';
import '../../../core/models/chat_model.dart';
import 'chat_conversation_screen.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final _databaseService = DatabaseService();
  final String _currentUserId = 'current_user_id'; // Replace with actual current user ID

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Messages',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF002147),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Your conversations',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFF999999),
                    ),
                  ),
                ],
              ),
            ),

            // Chat List
            Expanded(
              child: StreamBuilder<List<ChatModel>>(
                stream: _databaseService.getChats(_currentUserId),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(
                      child: CircularProgressIndicator(
                        color: theme.colorScheme.primary,
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error_outline, size: 48, color: Color(0xFFC1CCCC)),
                          const SizedBox(height: 12),
                          Text(
                            'Error loading messages',
                            style: theme.textTheme.titleSmall,
                          ),
                        ],
                      ),
                    );
                  }

                  final chats = snapshot.data ?? [];
                  if (chats.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.chat_outlined, size: 48, color: Color(0xFFC1CCCC)),
                          const SizedBox(height: 12),
                          Text(
                            'No conversations yet',
                            style: theme.textTheme.titleSmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Start a conversation with someone',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: const Color(0xFF999999),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: chats.length,
                    itemBuilder: (context, index) {
                      return _buildChatTile(context, chats[index], theme);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChatTile(BuildContext context, ChatModel chat, ThemeData theme) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ChatConversationScreen(
                chatId: chat.id,
                participantName: chat.participantName,
                participantAvatar: chat.participantAvatar,
                isVerifiedMentor: chat.isVerifiedMentor,
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          child: Row(
            children: [
              // Avatar
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFF5F7F8),
                  border: Border.all(
                    color: chat.isVerifiedMentor
                        ? const Color(0xFF10b981)
                        : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: chat.participantAvatar != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(28),
                        child: Image.network(
                          chat.participantAvatar!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Center(
                              child: Icon(
                                Icons.person,
                                size: 28,
                                color: const Color(0xFF999999),
                              ),
                            );
                          },
                        ),
                      )
                    : Center(
                        child: Icon(
                          Icons.person,
                          size: 28,
                          color: const Color(0xFF999999),
                        ),
                      ),
              ),

              const SizedBox(width: 12),

              // Chat Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            chat.participantName,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF002147),
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (chat.isVerifiedMentor)
                          const Padding(
                            padding: EdgeInsets.only(left: 6),
                            child: Icon(
                              Icons.verified,
                              size: 16,
                              color: Color(0xFF10b981),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      chat.lastMessage,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: const Color(0xFF666666),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 12),

              // Timestamp
              Text(
                _formatTime(chat.timestamp),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: const Color(0xFF999999),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d';
    } else {
      return '${dateTime.day}/${dateTime.month}';
    }
  }
}
