import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProfileController extends GetxController {
  var isLoading = true.obs;
  var userData = {}.obs;

  Future<void> getProfile() async {
    try {
      isLoading(true);
      final userID = FirebaseAuth.instance.currentUser;
      DocumentSnapshot snapshot = await FirebaseFirestore.instance
          .collection("users")
          .doc(userID!.uid)
          .get();

      if (snapshot.exists) {
        userData.value = snapshot.data() as Map<String, dynamic>;
      }
    } finally {
      isLoading(false);
    }
  }

  @override
  void onInit() {
    getProfile();
    super.onInit();
  }
}
