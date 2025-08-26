import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

class PeoplesController extends GetxController {
  var users = [].obs; // List of users from Firestore
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchUsers();
  }

  void fetchUsers() {
    isLoading.value = true;

    final currentUserId = FirebaseAuth.instance.currentUser!.uid;

    FirebaseFirestore.instance
        .collection('users')
        .where('uid', isNotEqualTo: currentUserId) // Exclude self
        .snapshots()
        .listen((snapshot) {
      users.value = snapshot.docs.map((doc) => doc.data()).toList();
      isLoading.value = false;
    });
  }
}
