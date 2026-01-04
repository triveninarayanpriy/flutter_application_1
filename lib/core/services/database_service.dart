import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/market_item_model.dart';
import '../models/chat_model.dart';
import '../models/message_model.dart';

class DatabaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Upload a new item listing to Firestore
  Future<void> uploadItem({
    required String title,
    required int price,
    required String category,
    required String condition,
    required String location,
    String? description,
    List<String>? imageUrls,
    bool isVerifiedSeller = false,
    String? sellerId,
  }) async {
    try {
      await _firestore.collection('listings').add({
        'title': title,
        'price': price,
        'category': category,
        'condition': condition,
        'location': location,
        'description': description ?? '',
        'imageUrls': imageUrls ?? [],
        'isVerifiedSeller': isVerifiedSeller,
        'sellerId': sellerId ?? '',
        'timestamp': FieldValue.serverTimestamp(),
        'createdAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw Exception('Failed to upload item: $e');
    }
  }

  // Get all items from Firestore ordered by timestamp (newest first)
  Stream<List<MarketItemModel>> getItems() {
    try {
      return _firestore
          .collection('listings')
          .orderBy('timestamp', descending: true)
          .snapshots()
          .map((snapshot) {
            return snapshot.docs.map((doc) {
              final data = doc.data();

              // Calculate distance (mock data for now)
              final distances = [
                '0.3 km',
                '0.5 km',
                '0.8 km',
                '1.2 km',
                '1.5 km',
                '2.0 km',
              ];
              final distance = distances[doc.hashCode % distances.length];

              return MarketItemModel(
                title: data['title'] as String? ?? 'Unknown',
                price: data['price'] as int? ?? 0,
                distance: distance,
                condition: data['condition'] as String? ?? 'Used',
                imageUrl: (data['imageUrls'] as List?)?.isNotEmpty == true
                    ? (data['imageUrls'] as List).first as String
                    : null,
                isVerifiedSeller: data['isVerifiedSeller'] as bool? ?? false,
              );
            }).toList();
          });
    } catch (e) {
      throw Exception('Failed to fetch items: $e');
    }
  }

  // Get items by category
  Stream<List<MarketItemModel>> getItemsByCategory(String category) {
    try {
      return _firestore
          .collection('listings')
          .where('category', isEqualTo: category)
          .orderBy('timestamp', descending: true)
          .snapshots()
          .map((snapshot) {
            return snapshot.docs.map((doc) {
              final data = doc.data();
              final distances = [
                '0.3 km',
                '0.5 km',
                '0.8 km',
                '1.2 km',
                '1.5 km',
                '2.0 km',
              ];
              final distance = distances[doc.hashCode % distances.length];

              return MarketItemModel(
                title: data['title'] as String? ?? 'Unknown',
                price: data['price'] as int? ?? 0,
                distance: distance,
                condition: data['condition'] as String? ?? 'Used',
                imageUrl: (data['imageUrls'] as List?)?.isNotEmpty == true
                    ? (data['imageUrls'] as List).first as String
                    : null,
                isVerifiedSeller: data['isVerifiedSeller'] as bool? ?? false,
              );
            }).toList();
          });
    } catch (e) {
      throw Exception('Failed to fetch items by category: $e');
    }
  }

  // Get items posted by a specific user
  Stream<List<MarketItemModel>> getUserListings(String sellerId) {
    try {
      return _firestore
          .collection('listings')
          .where('sellerId', isEqualTo: sellerId)
          .orderBy('timestamp', descending: true)
          .snapshots()
          .map((snapshot) {
            return snapshot.docs.map((doc) {
              final data = doc.data();

              return MarketItemModel(
                title: data['title'] as String? ?? 'Unknown',
                price: data['price'] as int? ?? 0,
                distance: '0 km',
                condition: data['condition'] as String? ?? 'Used',
                imageUrl: (data['imageUrls'] as List?)?.isNotEmpty == true
                    ? (data['imageUrls'] as List).first as String
                    : null,
                isVerifiedSeller: data['isVerifiedSeller'] as bool? ?? false,
              );
            }).toList();
          });
    } catch (e) {
      throw Exception('Failed to fetch user listings: $e');
    }
  }

  // Delete an item listing
  Future<void> deleteItem(String docId) async {
    try {
      await _firestore.collection('listings').doc(docId).delete();
    } catch (e) {
      throw Exception('Failed to delete item: $e');
    }
  }

  // Update an item listing
  Future<void> updateItem(String docId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('listings').doc(docId).update(data);
    } catch (e) {
      throw Exception('Failed to update item: $e');
    }
  }

  // ==================== CHAT METHODS ====================

  // Send a message in a conversation
  Future<void> sendMessage({
    required String chatId,
    required String senderId,
    required String senderName,
    required String text,
    String? recipientUserId,
    String? participantAvatar,
    bool isVerifiedMentor = false,
  }) async {
    try {
      // Add message to messages sub-collection
      await _firestore
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .add({
            'senderId': senderId,
            'senderName': senderName,
            'text': text,
            'timestamp': FieldValue.serverTimestamp(),
          });

      // Update chat's lastMessage and timestamp
      await _firestore.collection('chats').doc(chatId).update({
        'lastMessage': text,
        'timestamp': FieldValue.serverTimestamp(),
      });

      // Send push notification to recipient
      if (recipientUserId != null) {
        try {
          await _createPushNotificationPayload(
            recipientUserId: recipientUserId,
            senderName: senderName,
            messagePreview: text.length > 50
                ? '${text.substring(0, 50)}...'
                : text,
            chatId: chatId,
            participantAvatar: participantAvatar,
            isVerifiedMentor: isVerifiedMentor,
          );
          // In production, send this payload to FCM
          // For now, we just create the payload structure
        } catch (e) {
          // Log error but don't fail message sending
          debugPrint('Failed to send notification: $e');
        }
      }
    } catch (e) {
      throw Exception('Failed to send message: $e');
    }
  }

  Stream<List<MessageModel>> getMessages(String chatId) {
    try {
      return _firestore
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .orderBy('timestamp', descending: false)
          .snapshots()
          .map((snapshot) {
            return snapshot.docs.map((doc) {
              return MessageModel.fromJson(doc.data(), doc.id);
            }).toList();
          });
    } catch (e) {
      throw Exception('Failed to fetch messages: $e');
    }
  }

  // Get all chats for the current user
  Stream<List<ChatModel>> getChats(String userId) {
    try {
      return _firestore
          .collection('chats')
          .where('participants', arrayContains: userId)
          .orderBy('timestamp', descending: true)
          .snapshots()
          .map((snapshot) {
            return snapshot.docs.map((doc) {
              return ChatModel.fromJson(doc.data(), doc.id);
            }).toList();
          });
    } catch (e) {
      throw Exception('Failed to fetch chats: $e');
    }
  }

  // Create or get existing chat
  Future<String> getOrCreateChat({
    required String userId,
    required String otherUserId,
    required String otherUserName,
    bool isVerifiedMentor = false,
  }) async {
    try {
      // Check if chat already exists
      final existingChat = await _firestore
          .collection('chats')
          .where(
            'participants',
            isEqualTo: [userId, otherUserId].toList()..sort(),
          )
          .limit(1)
          .get();

      if (existingChat.docs.isNotEmpty) {
        return existingChat.docs.first.id;
      }

      // Create new chat
      final chatRef = await _firestore.collection('chats').add({
        'participants': [userId, otherUserId],
        'participantName': otherUserName,
        'lastMessage': '',
        'timestamp': FieldValue.serverTimestamp(),
        'isVerifiedMentor': isVerifiedMentor,
      });

      return chatRef.id;
    } catch (e) {
      throw Exception('Failed to create/get chat: $e');
    }
  }

  // ==================== USER VERIFICATION ====================

  /// Update user verification status
  Future<void> updateUserVerification({
    required String userId,
    required String idCardUrl,
  }) async {
    try {
      await _firestore.collection('users').doc(userId).set({
        'isVerified': false,
        'isVerificationPending': true,
        'idCardUrl': idCardUrl,
        'verificationSubmittedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      throw Exception('Failed to update user verification: $e');
    }
  }

  /// Get user verification status
  Future<Map<String, dynamic>> getUserVerificationStatus(String userId) async {
    try {
      final userDoc = await _firestore.collection('users').doc(userId).get();
      return userDoc.data() ?? {};
    } catch (e) {
      throw Exception('Failed to fetch user verification status: $e');
    }
  }

  // ==================== NOTIFICATION & TOKEN MANAGEMENT ====================

  /// Save or update FCM token for a user
  Future<void> saveFCMToken(String userId, String fcmToken) async {
    try {
      await _firestore.collection('users').doc(userId).set({
        'fcmToken': fcmToken,
        'fcmTokenUpdatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      throw Exception('Failed to save FCM token: $e');
    }
  }

  /// Send push notification (simulated helper method)
  /// In production, this would be handled by Firebase Cloud Functions
  Future<Map<String, dynamic>> _createPushNotificationPayload({
    required String recipientUserId,
    required String senderName,
    required String messagePreview,
    required String chatId,
    String? participantAvatar,
    bool isVerifiedMentor = false,
  }) async {
    try {
      // Get recipient's FCM token
      final userDoc = await _firestore
          .collection('users')
          .doc(recipientUserId)
          .get();
      final fcmToken = userDoc.data()?['fcmToken'] as String?;

      if (fcmToken == null) {
        throw Exception('Recipient FCM token not found');
      }

      // Create notification payload
      final payload = {
        'notification': {'title': senderName, 'body': messagePreview},
        'data': {
          'chatId': chatId,
          'participantName': senderName,
          'participantAvatar': participantAvatar ?? '',
          'isVerifiedMentor': isVerifiedMentor.toString(),
          'type': 'message',
        },
        'token': fcmToken,
      };

      // In a real app, send this payload to Firebase Cloud Messaging API
      // For now, we just return the structure
      return payload;
    } catch (e) {
      throw Exception('Failed to create push notification payload: $e');
    }
  }
}
