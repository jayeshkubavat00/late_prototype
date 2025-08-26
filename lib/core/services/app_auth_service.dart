import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:get/get.dart';
import 'package:inter_city_mob/core/routes/app_router.dart';
import '../../shared/extensions/app_helper.dart';
import '../utils/app_snackbar.dart';

class AppAuthService extends GetxService {
  // Authentication variables
  final _isLoggedIn = false.obs;
  final _fullName = ''.obs;
  final _email = ''.obs;
  final _photoUrl = ''.obs; // added
  String? _password;

  // Location tracking variables
  final _locationPermissionGranted = false.obs;
  final _trackingEnabled = false.obs;

  // Getters
  bool get isLoggedIn => _isLoggedIn.value;
  String get fullName => _fullName.value;
  String get email => _email.value;
  String get photoUrl => _photoUrl.value; // added
  bool get locationPermissionGranted => _locationPermissionGranted.value;
  bool get trackingEnabled => _trackingEnabled.value;

  // Generate unique user ID
  String get userId => _generateUserId();

  String _generateUserId() {
    if (_email.value.isNotEmpty) {
      return _email.value
          .replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_')
          .toLowerCase();
    }
    return 'anonymous_user';
  }

  // Create account
  void createAccount({
    required String fullName,
    required String email,
    required String password,
  }) {
    _fullName.value = fullName;
    _email.value = email;
    _password = password;
    _isLoggedIn.value = true;
  }

  // Login
  bool login(String email, String password) {
    if (_email.value == email && _password == password) {
      _isLoggedIn.value = true;
      return true;
    }
    return false;
  }

  // Logout
  void logout() {
    _isLoggedIn.value = false;
    _locationPermissionGranted.value = false;
    _trackingEnabled.value = false;
    _photoUrl.value = '';
  }

  // Update location permission
  void updateLocationPermission(bool granted) {
    _locationPermissionGranted.value = granted;
  }

  // Update tracking status
  void updateTrackingStatus(bool enabled) {
    _trackingEnabled.value = enabled;
  }

  // Get formatted user info
  String get userDisplayInfo {
    return "$fullName ($email)";
  }

  // ---------------- Google Sign-In ----------------
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  /// Sign in with Google (returns Map with email, fullName, photoUrl)
  Future<Map<String, String>?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? account = await _googleSignIn.signIn();

      if (account == null) {
        AppSnackbar.info('You cancelled Google Sign-In');
        return null;
      }

      // Get authentication tokens
      final GoogleSignInAuthentication authenticationData =
          await account.authentication;

      // ✅ Create Firebase credential using Google tokens
      final credential = GoogleAuthProvider.credential(
        accessToken: authenticationData.accessToken,
        idToken: authenticationData.idToken,
      );

      // ✅ Sign in with Firebase
      final UserCredential userCredential =
          await FirebaseAuth.instance.signInWithCredential(credential);
      final User? user = userCredential.user;

      if (user == null) {
        AppSnackbar.failure('Firebase Sign-In failed.');
        return null;
      }

      _fullName.value = user.displayName ?? account.displayName ?? '';
      _email.value = user.email ?? account.email;
      _photoUrl.value = user.photoURL ?? account.photoUrl ?? '';
      _isLoggedIn.value = true;

      // ✅ Firestore reference
      final usersRef = FirebaseFirestore.instance.collection('users');
      final userDoc = await usersRef.doc(user.uid).get();

      if (userDoc.exists) {
        // 🔹 Update only login info if user already exists
        await usersRef.doc(user.uid).update({
          'fullName': _fullName.value,
          'email': _email.value,
          'photoUrl': _photoUrl.value,
          'lastLogin': FieldValue.serverTimestamp(),
        });
      } else {
        // 🔹 Create new user document
        await usersRef.doc(user.uid).set({
          'uid': user.uid,
          'fullName': _fullName.value,
          'email': _email.value,
          'photoUrl': _photoUrl.value,
          'createdAt': FieldValue.serverTimestamp(),
          'lastLogin': FieldValue.serverTimestamp(),
        });
      }

      AppSnackbar.success('Signed in as ${_fullName.value}');

      return {
        'fullName': _fullName.value,
        'email': _email.value,
        'photoUrl': _photoUrl.value,
        'firebaseUid': user.uid,
        'idToken': authenticationData.idToken ?? '',
        'accessToken': authenticationData.accessToken ?? '',
        'serverAuthCode': account.serverAuthCode ?? '',
      };
    } catch (e) {
      AppSnackbar.failure('Google Sign-In failed. Please try again.');
      log("Google Sign-In Exception: $e");
      return null;
    }
  }

  static Future<void> signOut() async {
    await FirebaseAuth.instance.signOut().then(
      (value) {
        Get.toNamed(AppRoutes.login);
      },
    );
  }

  final _firestore = FirebaseFirestore.instance;

  Future<void> removeTrip(String tripId) async {
    try {
      final tripRef = _firestore.collection("trips").doc(tripId);
      final snapshot = await tripRef.get();

      if (!snapshot.exists) {
        Get.snackbar("❌ Error", "Trip not found");
        return;
      }

      final data = snapshot.data();
      final String status = data?['status'] ?? "";

      // ✅ Check status and 20+ minutes
      if ((status == "end-trip" || status == "started")) {
        await tripRef.delete();
        Get.snackbar(
            "✅ Trip Removed", "Your trip was ended and has been removed.");
      } else {}
    } catch (e) {
      Get.snackbar("❌ Error", e.toString());
    } finally {}
  }
}
