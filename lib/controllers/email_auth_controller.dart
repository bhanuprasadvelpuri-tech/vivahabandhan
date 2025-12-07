import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../screens/home_screen.dart';
import '../screens/biodata_screen.dart';
import '../screens/terms_and_conditions_screen.dart';
import '../screens/photo_upload_screen.dart';
import '../screens/login_screen.dart';
import '../firebase_options.dart';

class EmailAuthController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  late final GoogleSignIn _googleSignIn;
  
  final RxBool isLoading = false.obs;
  final RxString email = ''.obs;
  final RxString password = ''.obs;

  @override
  void onInit() {
    super.onInit();
    print('🔵 EmailAuthController initialized');
    
    // Initialize GoogleSignIn with web client ID from Firebase options
    try {
      final androidOptions = DefaultFirebaseOptions.android;
      // Use androidClientId if available, otherwise GoogleSignIn will use default from google-services.json
      final clientId = androidOptions.androidClientId;
      if (clientId != null && clientId.isNotEmpty) {
        print('🔵 [GOOGLE] Using OAuth client ID: $clientId');
        _googleSignIn = GoogleSignIn(clientId: clientId);
      } else {
        print('🔵 [GOOGLE] No clientId specified, using default from google-services.json');
        _googleSignIn = GoogleSignIn();
      }
    } catch (e) {
      print('🔴 [GOOGLE] Error initializing GoogleSignIn: $e');
      _googleSignIn = GoogleSignIn();
    }
    
    try {
      print('🔵 FirebaseAuth instance: ${_auth.app.name}');
      print('🔵 Firebase project ID: ${_auth.app.options.projectId}');
      print('🔵 Current user: ${_auth.currentUser?.email ?? 'null'}');
      if (_auth.currentUser != null) {
        print('🔵 User ID: ${_auth.currentUser!.uid}');
      }
    } catch (e) {
      print('🔴 Error checking Firebase: $e');
    }
  }

  Future<User?> loginWithEmail(String email, String password) async {
    try {
      print('🔵 [LOGIN] ========================================');
      print('🔵 [LOGIN] Starting email/password login');
      print('🔵 [LOGIN] Email: ${email.trim()}');
      print('🔵 [LOGIN] Password length: ${password.length}');
      
      isLoading.value = true;
      
      print('🔵 [LOGIN] Calling signInWithEmailAndPassword...');
      final UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      
      print('🔵 [LOGIN] ✅ Success! User: ${userCredential.user?.email}');
      print('🔵 [LOGIN] User ID: ${userCredential.user?.uid}');
      
      isLoading.value = false;
      
      final user = userCredential.user;
      if (user != null) {
        print('🔵 [LOGIN] ✅ Login successful, user: ${user.email}');
        return user;
      }
      
      return null;
      
    } on FirebaseAuthException catch (e) {
      isLoading.value = false;
      print('🔴 [LOGIN] FirebaseAuthException: ${e.code}');
      print('🔴 [LOGIN] Error message: ${e.message}');
      
      String errorMessage = 'Login failed. Please try again.';
      
      switch (e.code) {
        case 'user-not-found':
          errorMessage = 'No user found with this email address.';
          break;
        case 'wrong-password':
          errorMessage = 'Wrong password provided for this user.';
          break;
        case 'invalid-email':
          errorMessage = 'The email address is invalid.';
          break;
        case 'user-disabled':
          errorMessage = 'This user account has been disabled.';
          break;
        case 'too-many-requests':
          errorMessage = 'Too many failed login attempts. Please try again later.';
          break;
        case 'network-request-failed':
          errorMessage = 'Network error. Please check your internet connection.';
          break;
        case 'invalid-credential':
          errorMessage = 'Invalid email or password.';
          break;
        case 'operation-not-allowed':
          errorMessage = 'Email/password sign-in is not enabled.';
          break;
        default:
          errorMessage = 'Login failed: ${e.message ?? e.code}';
      }
      
      print('🔴 [LOGIN] Showing error snackbar: $errorMessage');
      Get.snackbar(
        'Login Error',
        errorMessage,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
        margin: const EdgeInsets.all(16),
      );
      return null;
    } catch (e, stackTrace) {
      isLoading.value = false;
      print('🔴 [LOGIN] Unexpected error: $e');
      print('🔴 [LOGIN] Stack trace: $stackTrace');
      
      Get.snackbar(
        'Error',
        'An unexpected error occurred: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
        margin: const EdgeInsets.all(16),
      );
      return null;
    }
  }

  Future<User?> registerWithEmail(String email, String password, {String? name}) async {
    try {
      print('🔵 [REGISTER] ========================================');
      print('🔵 [REGISTER] Starting email/password signup');
      print('🔵 [REGISTER] Email: ${email.trim()}');
      print('🔵 [REGISTER] Name: ${name ?? 'not provided'}');
      print('🔵 [REGISTER] Password length: ${password.length}');
      
      isLoading.value = true;
      
      print('🔵 [REGISTER] Calling createUserWithEmailAndPassword...');
      final UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      
      // Update display name if provided
      if (name != null && name.isNotEmpty && userCredential.user != null) {
        print('🔵 [REGISTER] Updating display name...');
        await userCredential.user!.updateDisplayName(name.trim());
        await userCredential.user!.reload();
      }
      
      print('🔵 [REGISTER] ✅ Success! User: ${userCredential.user?.email}');
      print('🔵 [REGISTER] User ID: ${userCredential.user?.uid}');
      
      isLoading.value = false;
      
      Get.snackbar(
        'Success',
        'Account created successfully!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
        margin: const EdgeInsets.all(16),
      );
      
      final user = userCredential.user;
      if (user != null) {
        print('🔵 [REGISTER] ✅ Registration successful, user: ${user.email}');
        return user;
      }
      
      return null;
      
    } on FirebaseAuthException catch (e) {
      isLoading.value = false;
      print('🔴 [REGISTER] FirebaseAuthException: ${e.code}');
      print('🔴 [REGISTER] Error message: ${e.message}');
      
      String errorMessage = 'Sign up failed. Please try again.';
      
      switch (e.code) {
        case 'weak-password':
          errorMessage = 'The password provided is too weak.';
          break;
        case 'email-already-in-use':
          errorMessage = 'An account already exists for that email.';
          break;
        case 'invalid-email':
          errorMessage = 'The email address is invalid.';
          break;
        case 'operation-not-allowed':
          errorMessage = 'Email/password sign-up is not enabled.';
          break;
        default:
          errorMessage = 'Sign up failed: ${e.message ?? e.code}';
      }
      
      print('🔴 [REGISTER] Showing error snackbar: $errorMessage');
      Get.snackbar(
        'Sign Up Error',
        errorMessage,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
        margin: const EdgeInsets.all(16),
      );
      return null;
    } catch (e, stackTrace) {
      isLoading.value = false;
      print('🔴 [REGISTER] Unexpected error: $e');
      print('🔴 [REGISTER] Stack trace: $stackTrace');
      
      Get.snackbar(
        'Error',
        'An unexpected error occurred: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
        margin: const EdgeInsets.all(16),
      );
      return null;
    }
  }

  Future<User?> signInWithGoogle() async {
    try {
      print('🔵 [GOOGLE] ========================================');
      print('🔵 [GOOGLE] Starting Google sign-in');
      
      isLoading.value = true;
      
      print('🔵 [GOOGLE] Calling GoogleSignIn.signIn()...');
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      
      if (googleUser == null) {
        print('🟡 [GOOGLE] User cancelled the sign-in');
        isLoading.value = false;
        return null;
      }

      print('🔵 [GOOGLE] ✅ Google user obtained: ${googleUser.email}');
      print('🔵 [GOOGLE] Getting authentication...');
      
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      print('🔵 [GOOGLE] ✅ Authentication obtained');
      print('🔵 [GOOGLE] Access token: ${googleAuth.accessToken != null ? "present" : "null"}');
      print('🔵 [GOOGLE] ID token: ${googleAuth.idToken != null ? "present" : "null"}');
      
      print('🔵 [GOOGLE] Creating credential...');
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      print('🔵 [GOOGLE] Signing in with credential...');
      final UserCredential userCredential = await _auth.signInWithCredential(credential);
      
      print('🔵 [GOOGLE] ✅ Success! User: ${userCredential.user?.email}');
      print('🔵 [GOOGLE] User ID: ${userCredential.user?.uid}');
      print('🔵 [GOOGLE] Current displayName: ${userCredential.user?.displayName}');
      print('🔵 [GOOGLE] Google displayName: ${googleUser.displayName}');
      
      // Update display name from Google account if available
      if (userCredential.user != null && googleUser.displayName != null && googleUser.displayName!.isNotEmpty) {
        try {
          print('🔵 [GOOGLE] Updating display name to: ${googleUser.displayName}');
          await userCredential.user!.updateDisplayName(googleUser.displayName);
          print('🔵 [GOOGLE] Display name updated, reloading user...');
          await userCredential.user!.reload();
          final updatedUser = _auth.currentUser;
          print('🔵 [GOOGLE] ✅ User reloaded. New displayName: ${updatedUser?.displayName}');
        } catch (e) {
          print('🟡 [GOOGLE] Warning: Could not update display name: $e');
          // Continue even if display name update fails
        }
      }
      
      isLoading.value = false;
      
      final user = userCredential.user;
      if (user != null) {
        print('🔵 [GOOGLE] ✅ Google sign-in successful, user: ${user.email}');
        // Call navigateAfterAuth to handle navigation
        await navigateAfterAuth(user);
        return user;
      }
      
      return null;
      
    } on FirebaseAuthException catch (e) {
      isLoading.value = false;
      print('🔴 [GOOGLE] FirebaseAuthException: ${e.code}');
      print('🔴 [GOOGLE] Error message: ${e.message}');
      
      String errorMessage = 'Google sign-in failed. Please try again.';
      
      switch (e.code) {
        case 'account-exists-with-different-credential':
          errorMessage = 'An account already exists with a different sign-in method.';
          break;
        case 'invalid-credential':
          errorMessage = 'Invalid credential. Please try again.';
          break;
        case 'operation-not-allowed':
          errorMessage = 'Google sign-in is not enabled.';
          break;
        case 'user-disabled':
          errorMessage = 'This user account has been disabled.';
          break;
        case 'user-not-found':
          errorMessage = 'User not found.';
          break;
        default:
          errorMessage = 'Google sign-in failed: ${e.message ?? e.code}';
      }
      
      print('🔴 [GOOGLE] Showing error snackbar: $errorMessage');
      Get.snackbar(
        'Google Sign-In Error',
        errorMessage,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
        margin: const EdgeInsets.all(16),
      );
      return null;
    } catch (e, stackTrace) {
      isLoading.value = false;
      print('🔴 [GOOGLE] Unexpected error: $e');
      print('🔴 [GOOGLE] Stack trace: $stackTrace');
      
      Get.snackbar(
        'Error',
        'Google sign-in failed: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
        margin: const EdgeInsets.all(16),
      );
      return null;
    }
  }

  Future<void> signOut() async {
    try {
      print('🔵 [SIGNOUT] Starting sign out');
      await _googleSignIn.signOut();
      await _auth.signOut();
      print('🔵 [SIGNOUT] ✅ Success');
      Get.offAll(() => const LoginScreen());
    } catch (e) {
      print('🔴 [SIGNOUT] Error: $e');
      Get.snackbar(
        'Error',
        'Sign out failed: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.colorScheme.error,
        colorText: Get.theme.colorScheme.onError,
        duration: const Duration(seconds: 3),
      );
    }
  }

  Future<void> navigateAfterAuth(User user) async {
    final userId = user.uid;
    try {
      print('🔵 [NAV] Checking user status for: $userId');
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .get();

      if (!userDoc.exists) {
        print('🔵 [NAV] User document does not exist, creating empty record and navigating to BiodataScreen');
        // Create empty user record
        await FirebaseFirestore.instance.collection('users').doc(userId).set({
          'email': _auth.currentUser?.email ?? '',
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
        Get.offAll(() => const BioDataScreen());
        return;
      }

      final data = userDoc.data() ?? {};
      final termsAccepted = data['termsAccepted'] as bool? ?? false;
      final isProfileComplete = data['isProfileComplete'] as bool? ?? false;

      print('🔵 [NAV] Terms accepted: $termsAccepted');
      print('🔵 [NAV] Profile complete: $isProfileComplete');

      // Check which step is missing - NEW FLOW: Biodata → Terms → Photo Upload
      final hasBiodata = data['fullName'] != null &&
          data['age'] != null &&
          data['heightCm'] != null &&
          data['education'] != null &&
          data['profession'] != null &&
          data['city'] != null;
      final galleryPhotos = data['galleryPhotos'] as List? ?? [];
      final hasPhotos = galleryPhotos.length >= 5;

      print('🔵 [NAV] Has biodata: $hasBiodata');
      print('🔵 [NAV] Has photos: $hasPhotos (${galleryPhotos.length})');

      if (!hasBiodata) {
        print('🔵 [NAV] Biodata incomplete, navigating to BioDataScreen');
        Get.offAll(() => const BioDataScreen());
      } else if (!termsAccepted) {
        print('🔵 [NAV] Terms not accepted, navigating to TermsAndConditionsScreen');
        Get.offAll(() => const TermsAndConditionsScreen());
      } else if (!hasPhotos) {
        print('🔵 [NAV] Photos incomplete, navigating to PhotoUploadScreen');
        Get.offAll(() => const PhotoUploadScreen());
      } else if (!isProfileComplete) {
        // Data exists but flag not set, update it
        await FirebaseFirestore.instance.collection('users').doc(userId).update({
          'isProfileComplete': true,
          'updatedAt': FieldValue.serverTimestamp(),
        });
        print('🔵 [NAV] Profile marked complete, navigating to HomeScreen');
        Get.offAll(() => const HomeScreen());
      } else {
        print('🔵 [NAV] All complete, navigating to HomeScreen');
        Get.offAll(() => const HomeScreen());
      }
    } catch (e) {
      print('🔴 [NAV] Error checking user status: $e');
      // Fallback to home
      print('🔵 [NAV] Fallback: navigating to HomeScreen');
      Get.offAll(() => const HomeScreen());
    }
  }
}
