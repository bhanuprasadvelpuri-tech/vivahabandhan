import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/premium_utils.dart';
import '../utils/app_theme.dart';

class MessageController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final RxBool isLoading = false.obs;
  final RxList<Map<String, dynamic>> chatRooms = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> messages = <Map<String, dynamic>>[].obs;
  final RxString currentChatRoomId = ''.obs;
  final RxString otherUserId = ''.obs;
  final RxString otherUserName = ''.obs;
  final RxString otherUserImageUrl = ''.obs;
  final TextEditingController messageController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    final currentUser = _auth.currentUser;
    print('🔵 [MESSAGE] MessageController initialized');
    print('🔵 [MESSAGE] Current User UID: ${currentUser?.uid ?? "NULL"}');
    print('🔵 [MESSAGE] Current User Email: ${currentUser?.email ?? "NULL"}');
    print('🔵 [MESSAGE] Firebase Auth State: ${currentUser != null ? "AUTHENTICATED" : "NOT AUTHENTICATED"}');
  }

  @override
  void onClose() {
    messageController.dispose();
    super.onClose();
  }

  // Get chat room ID from two user IDs
  String _getChatRoomId(String uid1, String uid2) {
    return uid1.compareTo(uid2) < 0 ? '${uid1}_$uid2' : '${uid2}_$uid1';
  }

  // Load all chat rooms for current user
  Stream<List<Map<String, dynamic>>> getChatRoomsStream() {
    final currentUserId = _auth.currentUser?.uid;
    print('🔵 [MESSAGE] getChatRoomsStream called');
    print('🔵 [MESSAGE] Current User UID: ${currentUserId ?? "NULL"}');
    
    if (currentUserId == null) {
      print('🔴 [MESSAGE] No current user, returning empty stream');
      return Stream.value([]);
    }

    print('🔵 [MESSAGE] Setting up Firestore stream for chatRooms');
    print('🔵 [MESSAGE] Query: chatRooms where users arrayContains $currentUserId, ordered by lastMessageTime desc');
    
    return FirebaseFirestore.instance
        .collection('chatRooms')
        .where('users', arrayContains: currentUserId)
        .orderBy('lastMessageTime', descending: true)
        .snapshots()
        .map((snapshot) {
      print('🔵 [MESSAGE] Snapshot received: ${snapshot.docs.length} chat rooms');
      print('🔵 [MESSAGE] Snapshot metadata: hasPendingWrites=${snapshot.metadata.hasPendingWrites}, isFromCache=${snapshot.metadata.isFromCache}');
      
      if (snapshot.docs.isEmpty) {
        print('🟡 [MESSAGE] No chat rooms found for user');
      }
      
      return snapshot.docs.map((doc) {
        final data = doc.data();
        final users = List<String>.from(data['users'] ?? []);
        final otherUserId = users.firstWhere(
          (uid) => uid != currentUserId,
          orElse: () => '',
        );

        print('🔵 [MESSAGE] Chat Room: ${doc.id}, Other User: $otherUserId, Last Message: ${data['lastMessage']}');

        return {
          'chatRoomId': doc.id,
          'otherUserId': otherUserId,
          'lastMessage': data['lastMessage'] ?? '',
          'lastMessageTime': data['lastMessageTime'],
          'unreadCount': data['unreadCount'] ?? 0,
        };
      }).toList();
    });
  }

  // Load other user details
  Future<void> loadOtherUserDetails(String otherUserId) async {
    try {
      isLoading.value = true;
      final userDoc = await _firestore.collection('users').doc(otherUserId).get();
      
      if (userDoc.exists) {
        final userData = userDoc.data()!;
        otherUserName.value = userData['fullName'] ?? 'Unknown User';
        otherUserImageUrl.value = userData['profileImageUrl'] ?? '';
      } else {
        // Fallback to Firebase Auth if not in Firestore
        final user = _auth.currentUser;
        if (user != null) {
          otherUserName.value = user.displayName ?? 'Unknown User';
          otherUserImageUrl.value = user.photoURL ?? '';
        }
      }
      isLoading.value = false;
    } catch (e) {
      isLoading.value = false;
      print('🔴 [MESSAGE] Error loading user details: $e');
      otherUserName.value = 'Unknown User';
      otherUserImageUrl.value = '';
    }
  }

  // Initialize chat room
  Future<void> initializeChatRoom(String otherUserIdParam) async {
    try {
      print('🔵 [MESSAGE] initializeChatRoom called with otherUserId: $otherUserIdParam');
      final currentUserId = _auth.currentUser?.uid;
      print('🔵 [MESSAGE] Current User UID: ${currentUserId ?? "NULL"}');
      
      if (currentUserId == null) {
        print('🔴 [MESSAGE] Not authenticated');
        Get.snackbar(
          'Error',
          'Not authenticated',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      if (currentUserId == otherUserIdParam) {
        print('🔴 [MESSAGE] Cannot chat with yourself');
        Get.snackbar(
          'Error',
          'Cannot chat with yourself',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
        return;
      }

      otherUserId.value = otherUserIdParam;
      final chatRoomId = _getChatRoomId(currentUserId, otherUserIdParam);
      currentChatRoomId.value = chatRoomId;
      print('🔵 [MESSAGE] Chat Room ID: $chatRoomId');

      // Check if chat room exists
      print('🔵 [MESSAGE] Checking if chat room exists...');
      final chatRoomDoc = await _firestore.collection('chatRooms').doc(chatRoomId).get();
      print('🔵 [MESSAGE] Chat room exists: ${chatRoomDoc.exists}');

      if (!chatRoomDoc.exists) {
        // Create new chat room
        print('🔵 [MESSAGE] Creating new chat room...');
        await _firestore.collection('chatRooms').doc(chatRoomId).set({
          'users': [currentUserId, otherUserIdParam],
          'lastMessage': '',
          'lastMessageTime': FieldValue.serverTimestamp(),
          'unreadCount': 0,
          'createdAt': FieldValue.serverTimestamp(),
        });
        print('🔵 [MESSAGE] ✅ Created new chat room: $chatRoomId');
      } else {
        print('🔵 [MESSAGE] Chat room already exists');
      }

      // Load other user details
      await loadOtherUserDetails(otherUserIdParam);

      // Mark messages as seen
      await markMessagesAsSeen(chatRoomId);

      // Cleanup any expired messages for this chat room
      await _deleteExpiredMessages(chatRoomId);
    } catch (e, stackTrace) {
      print('🔴 [MESSAGE] Error initializing chat room: $e');
      print('🔴 [MESSAGE] Stack trace: $stackTrace');
      Get.snackbar(
        'Error',
        'Failed to initialize chat: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Delete messages whose expiresAt is older than now for a given chat room
  Future<void> _deleteExpiredMessages(String chatRoomId) async {
    try {
      final now = DateTime.now();
      print('🔵 [MESSAGE] Cleaning up expired messages for $chatRoomId at $now');

      final snapshot = await _firestore
          .collection('chatRooms')
          .doc(chatRoomId)
          .collection('messages')
          .where(
            'expiresAt',
            isLessThan: Timestamp.fromDate(now),
          )
          .get();

      if (snapshot.docs.isEmpty) {
        print('🔵 [MESSAGE] No expired messages to delete for $chatRoomId');
        return;
      }

      final batch = _firestore.batch();
      for (final doc in snapshot.docs) {
        print('🟡 [MESSAGE] Deleting expired message: ${doc.id}');
        batch.delete(doc.reference);
      }
      await batch.commit();
      print('🔵 [MESSAGE] ✅ Expired messages cleanup completed for $chatRoomId');
    } catch (e, stackTrace) {
      print('🔴 [MESSAGE] Error cleaning up expired messages: $e');
      print('🔴 [MESSAGE] Stack trace: $stackTrace');
      // Cleanup is best-effort; do not show error to user
    }
  }

  // Get messages stream for a chat room
  Stream<List<Map<String, dynamic>>> getMessagesStream(String chatRoomId) {
    print('🔵 [MESSAGE] getMessagesStream called for chatRoomId: $chatRoomId');
    
    return _firestore
        .collection('chatRooms')
        .doc(chatRoomId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) {
      print('🔵 [MESSAGE] Messages snapshot received: ${snapshot.docs.length} messages');
      print('🔵 [MESSAGE] Snapshot metadata: hasPendingWrites=${snapshot.metadata.hasPendingWrites}, isFromCache=${snapshot.metadata.isFromCache}');
      
      return snapshot.docs.map((doc) {
        final data = doc.data();
        print('🔵 [MESSAGE] Message: ${doc.id}, Sender: ${data['senderId']}, Text: ${data['text']}');
        return {
          'messageId': doc.id,
          'senderId': data['senderId'] ?? '',
          'text': data['text'] ?? '',
          'timestamp': data['timestamp'],
          'seen': data['seen'] ?? false,
        };
      }).toList();
    });
  }

  // Send message
  Future<void> sendMessage() async {
    try {
      final text = messageController.text.trim();
      print('🔵 [MESSAGE] sendMessage called with text: "$text"');
      
      if (text.isEmpty) {
        print('🟡 [MESSAGE] Message text is empty, returning');
        return;
      }

      // Profanity filter (English + Telugu)
      final lowerText = text.toLowerCase();
      const abusiveWords = [
        // English
        'fuck',
        'shit',
        'bitch',
        'asshole',
        'bastard',
        // Telugu (roman script)
        'lanja',
        'lanjakodaka',
        'modda',
        'puka',
        'dengu',
      ];

      final containsAbuse =
          abusiveWords.any((w) => lowerText.contains(w.toLowerCase()));

      if (containsAbuse) {
        print('🔴 [MESSAGE] Abusive content detected, blocking message');
        Get.snackbar(
          'Blocked',
          'Abusive language is not allowed',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      final currentUserId = _auth.currentUser?.uid;
      print('🔵 [MESSAGE] Current User UID: ${currentUserId ?? "NULL"}');
      
      if (currentUserId == null) {
        print('🔴 [MESSAGE] Not authenticated');
        Get.snackbar(
          'Error',
          'Not authenticated',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      // Premium check: limit messages for non-premium users
      final bool premium = isUserPremium();
      if (!premium) {
        final now = DateTime.now();
        final startOfDay = DateTime(now.year, now.month, now.day);
        final endOfDay = startOfDay.add(const Duration(days: 1));

        print('🔵 [MESSAGE] Checking daily message limit for user $currentUserId');

        try {
          final todayMessagesSnapshot = await _firestore
              .collectionGroup('messages')
              .where('senderId', isEqualTo: currentUserId)
              .where('timestamp',
                  isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
              .where('timestamp',
                  isLessThan: Timestamp.fromDate(endOfDay))
              .get();

          final sentToday = todayMessagesSnapshot.docs.length;
          print('🔵 [MESSAGE] Messages sent today: $sentToday');

          if (sentToday >= 3) {
            print('🟡 [MESSAGE] Daily message limit reached for non-premium user');
            Get.defaultDialog(
              title: 'Upgrade to Premium',
              middleText:
                  'You have reached your daily free message limit.\nUpgrade to Premium to continue unlimited chatting.',
              textConfirm: 'Upgrade Now',
              textCancel: 'Later',
              confirmTextColor: Colors.white,
              buttonColor: AppTheme.primaryColor,
              onConfirm: () {
                Get.back();
                Get.toNamed('/premium');
              },
            );
            return;
          }
        } catch (e, stackTrace) {
          print(
              '🔴 [MESSAGE] Error checking daily message limit: $e\n$stackTrace');
          // On error, do not block sending, just log
        }
      }

      if (currentChatRoomId.value.isEmpty) {
        print('🔴 [MESSAGE] Chat room not initialized');
        Get.snackbar(
          'Error',
          'Chat room not initialized',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      print('🔵 [MESSAGE] Chat Room ID: ${currentChatRoomId.value}');
      print('🔵 [MESSAGE] Attempting to write message to Firestore...');

      // Ensure chat room exists before writing message
      print('🔵 [MESSAGE] Ensuring chat room exists...');
      final chatRoomRef = _firestore.collection('chatRooms').doc(currentChatRoomId.value);
      final chatRoomDoc = await chatRoomRef.get();
      
      if (!chatRoomDoc.exists) {
        print('🔵 [MESSAGE] Chat room does not exist, creating it...');
        await chatRoomRef.set({
          'users': [currentUserId, otherUserId.value],
          'lastMessage': '',
          'lastMessageTime': FieldValue.serverTimestamp(),
          'unreadCount': 0,
          'createdAt': FieldValue.serverTimestamp(),
        });
        print('🔵 [MESSAGE] ✅ Chat room created successfully');
      } else {
        print('🔵 [MESSAGE] Chat room already exists');
      }

      // Add message to Firestore
      final messageRef = _firestore
          .collection('chatRooms')
          .doc(currentChatRoomId.value)
          .collection('messages');
      
      print('🔵 [MESSAGE] Message collection path: chatRooms/${currentChatRoomId.value}/messages');
      final expiresAt =
          DateTime.now().add(const Duration(hours: 24));

      final messageDoc = await messageRef.add({
        'senderId': currentUserId,
        'text': text,
        'timestamp': FieldValue.serverTimestamp(),
        'seen': false,
        'expiresAt': Timestamp.fromDate(expiresAt),
      });
      
      print('🔵 [MESSAGE] ✅ Message written to Firestore with ID: ${messageDoc.id}');

      // Update chat room last message
      print('🔵 [MESSAGE] Updating chat room last message...');
      await chatRoomRef.update({
        'lastMessage': text,
        'lastMessageTime': FieldValue.serverTimestamp(),
        'unreadCount': FieldValue.increment(1),
      });
      
      print('🔵 [MESSAGE] ✅ Chat room updated successfully');

      // Clear input
      messageController.clear();
      print('🔵 [MESSAGE] ✅ Message sent successfully - All operations completed');
    } catch (e, stackTrace) {
      print('🔴 [MESSAGE] ❌ Error sending message: $e');
      print('🔴 [MESSAGE] Error type: ${e.runtimeType}');
      print('🔴 [MESSAGE] Stack trace: $stackTrace');
      
      // Check for specific Firestore errors
      if (e.toString().contains('permission')) {
        print('🔴 [MESSAGE] PERMISSION DENIED - Check Firestore rules');
      }
      if (e.toString().contains('network')) {
        print('🔴 [MESSAGE] NETWORK ERROR - Check internet connection');
      }
      
      Get.snackbar(
        'Error',
        'Failed to send message: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Mark messages as seen
  Future<void> markMessagesAsSeen(String chatRoomId) async {
    try {
      final currentUserId = _auth.currentUser?.uid;
      if (currentUserId == null) return;

      // Get all unseen messages
      final messagesSnapshot = await _firestore
          .collection('chatRooms')
          .doc(chatRoomId)
          .collection('messages')
          .where('senderId', isNotEqualTo: currentUserId)
          .where('seen', isEqualTo: false)
          .get();

      // Update all unseen messages
      final batch = _firestore.batch();
      for (var doc in messagesSnapshot.docs) {
        batch.update(doc.reference, {'seen': true});
      }
      await batch.commit();

      // Reset unread count
      await _firestore.collection('chatRooms').doc(chatRoomId).update({
        'unreadCount': 0,
      });
    } catch (e) {
      print('🔴 [MESSAGE] Error marking messages as seen: $e');
    }
  }

  // Format timestamp
  String formatTimestamp(dynamic timestamp) {
    if (timestamp == null) return '';
    
    DateTime dateTime;
    if (timestamp is Timestamp) {
      dateTime = timestamp.toDate();
    } else {
      return '';
    }

    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays == 0) {
      // Today - show time
      return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    }
  }
}

