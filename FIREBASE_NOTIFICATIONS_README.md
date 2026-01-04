# Add these dependencies to your pubspec.yaml file:
#
# dependencies:
#   flutter:
#     sdk: flutter
#   firebase_core: ^2.24.0
#   firebase_messaging: ^14.6.0
#   flutter_local_notifications: ^16.3.0
#   image_picker: ^1.0.0
#   google_fonts: ^6.0.0
#   cloud_firestore: ^4.13.0
#   firebase_auth: ^4.12.0
#   firebase_storage: ^11.0.0
#
# dev_dependencies:
#   flutter_test:
#     sdk: flutter
#   flutter_lints: ^3.0.0
#
# Also ensure you have these Android configuration in android/app/build.gradle:
# - minSdkVersion: 21 (for Firebase Messaging support)
#
# For iOS, ensure you have:
# - iOS Deployment Target: 11.0 or higher in ios/Podfile
# - Push Notifications capability enabled in Xcode
#
# Firebase Cloud Functions Example (for production):
# This should be deployed to Firebase Functions:
#
# const functions = require("firebase-functions");
# const admin = require("firebase-admin");
#
# admin.initializeApp();
#
# exports.sendMessageNotification = functions.firestore
#   .document("chats/{chatId}/messages/{messageId}")
#   .onCreate(async (snap, context) => {
#     const message = snap.data();
#     const chatDoc = await admin
#       .firestore()
#       .collection("chats")
#       .doc(context.params.chatId)
#       .get();
#
#     const recipientId = chatDoc.data().participants.find(
#       (id) => id !== message.senderId
#     );
#
#     const recipientDoc = await admin
#       .firestore()
#       .collection("users")
#       .doc(recipientId)
#       .get();
#
#     const fcmToken = recipientDoc.data().fcmToken;
#
#     if (!fcmToken) return;
#
#     const payload = {
#       notification: {
#         title: message.senderName,
#         body: message.text.substring(0, 100),
#       },
#       data: {
#         chatId: context.params.chatId,
#         participantName: message.senderName,
#       },
#     };
#
#     await admin.messaging().sendToDevice(fcmToken, payload);
#   });
