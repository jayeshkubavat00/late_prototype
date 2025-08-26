import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ChatController extends GetxController {
  final TextEditingController messageController = TextEditingController();

  // Messages observable list
  var messages = <QueryDocumentSnapshot>[].obs;

  late String currentUserId;
  late String otherUserId;

  // Loading & error states
  var isSending = false.obs;
  var errorMessage = RxnString();

  // Generate unique chatId for 2 users
  String get chatId {
    if (currentUserId.hashCode <= otherUserId.hashCode) {
      return "${currentUserId}_$otherUserId";
    } else {
      return "${otherUserId}_$currentUserId";
    }
  }

  @override
  void onInit() {
    super.onInit();

    // Get arguments from navigation
    final args = Get.arguments as Map<String, dynamic>;
    currentUserId = FirebaseAuth.instance.currentUser!.uid;
    otherUserId = args['otherUserId'];

    _listenMessages();
  }

  void _listenMessages() {
    FirebaseFirestore.instance
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .listen((snapshot) {
      messages.value = snapshot.docs;
    }, onError: (e) {
      errorMessage.value = "Failed to load messages: $e";
    });
  }

  Future<void> sendMessage() async {
    if (messageController.text.trim().isEmpty) return;

    // agar already sending ho raha hai to return
    if (isSending.value) return;

    try {
      isSending.value = true;
      errorMessage.value = null;

      await FirebaseFirestore.instance
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .add({
        'senderId': currentUserId,
        'receiverId': otherUserId,
        'text': messageController.text.trim(),
        'timestamp': FieldValue.serverTimestamp(),
      });

      messageController.clear();
    } catch (e) {
      errorMessage.value = "Failed to send message: $e";
    } finally {
      isSending.value = false;
    }
  }
}
