import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'message_controller.dart';

class ChatRequestsController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final fb.FirebaseAuth _auth = fb.FirebaseAuth.instance;

  final RxBool isProcessing = false.obs;

  Stream<QuerySnapshot<Map<String, dynamic>>> getPendingRequestsStream() {
    final user = _auth.currentUser;
    if (user == null) {
      return const Stream.empty();
    }

    return _firestore
        .collection('chatRequests')
        .where('toUserId', isEqualTo: user.uid)
        .where('status', isEqualTo: 'pending')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  String _getChatRoomId(String uid1, String uid2) {
    return uid1.compareTo(uid2) < 0 ? '${uid1}_$uid2' : '${uid2}_$uid1';
  }

  Future<void> acceptRequest({
    required String requestId,
    required String fromUserId,
  }) async {
    try {
      isProcessing.value = true;
      final currentUser = _auth.currentUser;
      if (currentUser == null) {
        Get.snackbar(
          'Error',
          'Not authenticated',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFFD32F2F),
          colorText: const Color(0xFFFFFFFF),
        );
        isProcessing.value = false;
        return;
      }

      final currentUserId = currentUser.uid;
      final chatRoomId = _getChatRoomId(currentUserId, fromUserId);

      print(
          '🔵 [CHAT_REQUEST] Accepting request $requestId, creating chatRoom: $chatRoomId');

      // Update request status
      await _firestore
          .collection('chatRequests')
          .doc(requestId)
          .update({'status': 'accepted'});

      // Ensure chat room exists
      final chatRoomRef = _firestore.collection('chatRooms').doc(chatRoomId);
      final chatRoomDoc = await chatRoomRef.get();
      if (!chatRoomDoc.exists) {
        await chatRoomRef.set({
          'users': [currentUserId, fromUserId],
          'lastMessage': '',
          'lastMessageTime': FieldValue.serverTimestamp(),
          'unreadCount': 0,
          'createdAt': FieldValue.serverTimestamp(),
        });
        print('🔵 [CHAT_REQUEST] ✅ Chat room created: $chatRoomId');
      } else {
        print('🔵 [CHAT_REQUEST] Chat room already exists: $chatRoomId');
      }

      // Navigate to chat
      final messageController = Get.isRegistered<MessageController>()
          ? Get.find<MessageController>()
          : Get.put(MessageController());

      await messageController.initializeChatRoom(fromUserId);
      Get.toNamed('/chat');

      Get.snackbar(
        'Request Accepted',
        'You can now chat with this user.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF388E3C),
        colorText: const Color(0xFFFFFFFF),
        duration: const Duration(seconds: 2),
      );
    } catch (e, stackTrace) {
      print('🔴 [CHAT_REQUEST] Error accepting request: $e');
      print('🔴 [CHAT_REQUEST] Stack trace: $stackTrace');
      Get.snackbar(
        'Error',
        'Failed to accept request: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFD32F2F),
        colorText: const Color(0xFFFFFFFF),
      );
    } finally {
      isProcessing.value = false;
    }
  }

  Future<void> rejectRequest({
    required String requestId,
  }) async {
    try {
      isProcessing.value = true;
      print('🔵 [CHAT_REQUEST] Rejecting request $requestId');

      await _firestore
          .collection('chatRequests')
          .doc(requestId)
          .update({'status': 'rejected'});

      Get.snackbar(
        'Request Rejected',
        'Chat request has been rejected.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF757575),
        colorText: const Color(0xFFFFFFFF),
        duration: const Duration(seconds: 2),
      );
    } catch (e, stackTrace) {
      print('🔴 [CHAT_REQUEST] Error rejecting request: $e');
      print('🔴 [CHAT_REQUEST] Stack trace: $stackTrace');
      Get.snackbar(
        'Error',
        'Failed to reject request: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFD32F2F),
        colorText: const Color(0xFFFFFFFF),
      );
    } finally {
      isProcessing.value = false;
    }
  }
}


