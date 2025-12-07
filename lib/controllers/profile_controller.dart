import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import '../utils/app_theme.dart';

class ProfileController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _imagePicker = ImagePicker();

  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;
  final RxString profileImageUrl = ''.obs;
  final Rx<File?> selectedImage = Rx<File?>(null);

  // Form fields
  final RxString fullName = ''.obs;
  final RxString email = ''.obs;
  final RxString phoneNumber = ''.obs;
  final RxString gender = 'Male'.obs;
  final Rx<DateTime?> dateOfBirth = Rx<DateTime?>(null);
  final Rx<int?> age = Rx<int?>(null);
  final Rx<int?> heightCm = Rx<int?>(null);
  final RxString maritalStatus = ''.obs;
  final RxString city = ''.obs;
  final RxString state = ''.obs;
  final RxString country = ''.obs;
  final RxString education = ''.obs;
  final RxString profession = ''.obs;
  final RxString company = ''.obs;
  final RxString incomeRange = ''.obs;
  final RxString religion = ''.obs;
  final RxString caste = ''.obs;
  final RxString motherTongue = ''.obs;
  final RxBool isDebug = false.obs;
  final RxBool isPremium = false.obs;
  final Rx<DateTime?> premiumExpiry = Rx<DateTime?>(null);
  final RxBool boostActive = false.obs;
  final Rx<DateTime?> boostUntil = Rx<DateTime?>(null);
  final RxList<String> galleryPhotos = <String>[].obs;
  final RxBool isProfileComplete = false.obs;

  // Controllers for text fields
  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController phoneNumberController = TextEditingController();
  final TextEditingController bioController = TextEditingController();
  final TextEditingController ageController = TextEditingController();
  final TextEditingController heightController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController stateController = TextEditingController();
  final TextEditingController countryController = TextEditingController();
  final TextEditingController educationController = TextEditingController();
  final TextEditingController professionController = TextEditingController();
  final TextEditingController companyController = TextEditingController();
  final TextEditingController incomeRangeController = TextEditingController();
  final TextEditingController religionController = TextEditingController();
  final TextEditingController casteController = TextEditingController();
  final TextEditingController motherTongueController = TextEditingController();
  final TextEditingController familyDetailsController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    print('🔵 ProfileController initialized');
    loadProfile();
  }

  @override
  void onClose() {
    fullNameController.dispose();
    phoneNumberController.dispose();
    bioController.dispose();
    ageController.dispose();
    heightController.dispose();
    cityController.dispose();
    stateController.dispose();
    countryController.dispose();
    educationController.dispose();
    professionController.dispose();
    companyController.dispose();
    incomeRangeController.dispose();
    religionController.dispose();
    casteController.dispose();
    motherTongueController.dispose();
    familyDetailsController.dispose();
    super.onClose();
  }

  Future<void> loadProfile() async {
    try {
      isLoading.value = true;
      final User? user = _auth.currentUser;
      
      if (user == null) {
        print('🔴 [PROFILE] No user logged in');
        isLoading.value = false;
        Get.snackbar(
          'Error',
          'No user logged in',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      print('🔵 [PROFILE] Loading profile for user: ${user.uid}');
      
      // Fetch from Firestore
      final docSnapshot = await _firestore.collection('users').doc(user.uid).get();
      
      if (docSnapshot.exists) {
        // Profile exists in Firestore
        final data = docSnapshot.data()!;
        print('🔵 [PROFILE] Profile found in Firestore');
        
        fullName.value = data['fullName'] ?? user.displayName ?? '';
        email.value = data['email'] ?? user.email ?? '';
        phoneNumber.value = data['phoneNumber'] ?? '';
        gender.value = data['gender'] ?? 'Male';
        profileImageUrl.value = data['profileImageUrl'] ?? user.photoURL ?? '';
        age.value = data['age'] is int ? data['age'] as int : null;
        heightCm.value =
            data['heightCm'] is int ? data['heightCm'] as int : null;
        maritalStatus.value = (data['maritalStatus'] as String?) ?? '';
        city.value = (data['city'] as String?) ?? '';
        state.value = (data['state'] as String?) ?? '';
        country.value = (data['country'] as String?) ?? 'India';
        education.value = (data['education'] as String?) ?? '';
        profession.value = (data['profession'] as String?) ?? '';
        company.value = (data['company'] as String?) ?? '';
        incomeRange.value = (data['incomeRange'] as String?) ?? '';
        religion.value = (data['religion'] as String?) ?? '';
        caste.value = (data['caste'] as String?) ?? '';
        motherTongue.value = (data['motherTongue'] as String?) ?? '';
        isDebug.value = (data['isDebug'] as bool?) ?? false;
        isPremium.value = (data['isPremium'] as bool?) ?? false;
        isProfileComplete.value = (data['isProfileComplete'] as bool?) ?? false;

        // Premium expiry
        if (data['premiumExpiry'] != null) {
          try {
            final ts = data['premiumExpiry'] as Timestamp;
            premiumExpiry.value = ts.toDate();
          } catch (e) {
            premiumExpiry.value = null;
            print('🔴 [PROFILE] Error parsing premiumExpiry: $e');
          }
        } else {
          premiumExpiry.value = null;
        }

        // Boost fields
        boostActive.value = (data['boostActive'] as bool?) ?? false;
        if (data['boostUntil'] != null) {
          try {
            final ts = data['boostUntil'] as Timestamp;
            boostUntil.value = ts.toDate();
          } catch (e) {
            boostUntil.value = null;
            print('🔴 [PROFILE] Error parsing boostUntil: $e');
          }
        } else {
          boostUntil.value = null;
        }
        
        // Parse date of birth
        if (data['dateOfBirth'] != null) {
          final timestamp = data['dateOfBirth'] as Timestamp;
          dateOfBirth.value = timestamp.toDate();
        }

        // Gallery photos
        try {
          final rawGallery = data['galleryPhotos'];
          if (rawGallery is List) {
            galleryPhotos.assignAll(
              rawGallery.whereType<String>().toList(),
            );
          } else {
            galleryPhotos.clear();
          }
        } catch (e) {
          print('🔴 [PROFILE] Error parsing galleryPhotos: $e');
          galleryPhotos.clear();
        }
        
        // Update controllers
        fullNameController.text = fullName.value;
        phoneNumberController.text = phoneNumber.value;
        bioController.text = (data['bio'] as String?) ?? '';
        ageController.text = age.value != null ? age.value.toString() : '';
        heightController.text =
            heightCm.value != null ? heightCm.value.toString() : '';
        cityController.text = city.value;
        stateController.text = state.value;
        countryController.text = country.value.isNotEmpty
            ? country.value
            : 'India';
        educationController.text = education.value;
        professionController.text = profession.value;
        companyController.text = company.value;
        incomeRangeController.text = incomeRange.value;
        religionController.text = religion.value;
        casteController.text = caste.value;
        motherTongueController.text = motherTongue.value;
        familyDetailsController.text =
            (data['familyDetails'] as String?) ?? '';
      } else {
        // Profile doesn't exist, create from FirebaseAuth data
        print('🔵 [PROFILE] Profile not found, creating from Auth data');
        
        fullName.value = user.displayName ?? '';
        email.value = user.email ?? '';
        phoneNumber.value = '';
        gender.value = 'Male';
        profileImageUrl.value = user.photoURL ?? '';
        dateOfBirth.value = null;
        age.value = null;
        heightCm.value = null;
        maritalStatus.value = '';
        city.value = '';
        state.value = '';
        country.value = 'India';
        education.value = '';
        profession.value = '';
        company.value = '';
        incomeRange.value = '';
        religion.value = '';
        caste.value = '';
        motherTongue.value = '';
        isDebug.value = false;
        isPremium.value = false;
        premiumExpiry.value = null;
        boostActive.value = false;
        boostUntil.value = null;
        galleryPhotos.clear();
        isProfileComplete.value = false;
        
        // Update controllers
        fullNameController.text = fullName.value;
        phoneNumberController.text = '';
        bioController.text = '';
        ageController.text = '';
        heightController.text = '';
        cityController.text = '';
        stateController.text = '';
        countryController.text = 'India';
        educationController.text = '';
        professionController.text = '';
        companyController.text = '';
        incomeRangeController.text = '';
        religionController.text = '';
        casteController.text = '';
        motherTongueController.text = '';
        familyDetailsController.text = '';
        
        // Create initial profile in Firestore
        await _createInitialProfile(user);
      }

      // Handle premium expiry
      _checkPremiumExpiry(user.uid);
      // Handle boost expiry
      _checkBoostExpiry(user.uid);
      
      isLoading.value = false;
      print('🔵 [PROFILE] ✅ Profile loaded successfully');
    } catch (e, stackTrace) {
      isLoading.value = false;
      print('🔴 [PROFILE] Error loading profile: $e');
      print('🔴 [PROFILE] Stack trace: $stackTrace');
      
      Get.snackbar(
        'Error',
        'Failed to load profile: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    }
  }

  Future<void> _createInitialProfile(User user) async {
    try {
      await _firestore.collection('users').doc(user.uid).set({
        'fullName': user.displayName ?? '',
        'email': user.email ?? '',
        'phoneNumber': '',
        'gender': 'Male',
        'profileImageUrl': user.photoURL ?? '',
        'dateOfBirth': null,
        'isDebug': false,
        'isPremium': false,
        'premiumExpiry': null,
        'boostActive': false,
        'boostUntil': null,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      print('🔵 [PROFILE] Initial profile created');
    } catch (e) {
      print('🔴 [PROFILE] Error creating initial profile: $e');
    }
  }

  Future<void> pickImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (image != null) {
        selectedImage.value = File(image.path);
        print('🔵 [PROFILE] Image selected: ${image.path}');
        
        // Upload image immediately
        await uploadImage();
      }
    } catch (e) {
      print('🔴 [PROFILE] Error picking image: $e');
      Get.snackbar(
        'Error',
        'Failed to pick image: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> uploadImage() async {
    try {
      if (selectedImage.value == null) return;

      final User? user = _auth.currentUser;
      if (user == null) return;

      isSaving.value = true;
      print('🔵 [PROFILE] Uploading image...');

      // Create reference - use users/{uid}/profile.jpg structure
      final ref = _storage.ref()
          .child('users')
          .child(user.uid)
          .child('profile.jpg');

      // Upload file - use whenComplete to ensure upload completes before getting URL
      final uploadTask = ref.putFile(selectedImage.value!);
      final snapshot = await uploadTask.whenComplete(() => null);
      
      // Get download URL AFTER upload completes
      final downloadUrl = await snapshot.ref.getDownloadURL();
      profileImageUrl.value = downloadUrl;
      
      print('🔵 [PROFILE] ✅ Image uploaded: $downloadUrl');

      // Update Firestore
      await _firestore.collection('users').doc(user.uid).update({
        'profileImageUrl': downloadUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Update Firebase Auth photo URL
      await user.updatePhotoURL(downloadUrl);
      await user.reload();

      isSaving.value = false;
      
      Get.snackbar(
        'Success',
        'Profile image updated successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      isSaving.value = false;
      print('🔴 [PROFILE] Error uploading image: $e');
      Get.snackbar(
        'Error',
        'Failed to upload image: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> saveProfile() async {
    try {
      final User? user = _auth.currentUser;
      if (user == null) {
        Get.snackbar(
          'Error',
          'No user logged in',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      // Validate
      if (fullNameController.text.trim().isEmpty) {
        Get.snackbar(
          'Validation Error',
          'Please enter your full name',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
        return;
      }

      isSaving.value = true;
      print('🔵 [PROFILE] Saving profile...');

      // Prepare data
      int? parsedAge;
      if (ageController.text.trim().isNotEmpty) {
        parsedAge = int.tryParse(ageController.text.trim());
      }

      int? parsedHeight;
      if (heightController.text.trim().isNotEmpty) {
        parsedHeight = int.tryParse(heightController.text.trim());
      }

      final Map<String, dynamic> profileData = {
        'fullName': fullNameController.text.trim(),
        'email': email.value,
        'phoneNumber': phoneNumberController.text.trim(),
        'gender': gender.value,
        'profileImageUrl': profileImageUrl.value,
        'age': parsedAge,
        'heightCm': parsedHeight,
        'maritalStatus':
            maritalStatus.value.isNotEmpty ? maritalStatus.value : null,
        'bio': bioController.text.trim().isNotEmpty
            ? bioController.text.trim()
            : null,
        'city': cityController.text.trim().isNotEmpty
            ? cityController.text.trim()
            : null,
        'state': stateController.text.trim().isNotEmpty
            ? stateController.text.trim()
            : null,
        'country': (countryController.text.trim().isNotEmpty
                ? countryController.text.trim()
                : 'India'),
        'education': educationController.text.trim().isNotEmpty
            ? educationController.text.trim()
            : null,
        'profession': professionController.text.trim().isNotEmpty
            ? professionController.text.trim()
            : null,
        'company': companyController.text.trim().isNotEmpty
            ? companyController.text.trim()
            : null,
        'incomeRange': incomeRangeController.text.trim().isNotEmpty
            ? incomeRangeController.text.trim()
            : null,
        'religion': religionController.text.trim().isNotEmpty
            ? religionController.text.trim()
            : null,
        'caste': casteController.text.trim().isNotEmpty
            ? casteController.text.trim()
            : null,
        'motherTongue': motherTongueController.text.trim().isNotEmpty
            ? motherTongueController.text.trim()
            : null,
        'familyDetails': familyDetailsController.text.trim().isNotEmpty
            ? familyDetailsController.text.trim()
            : null,
        'galleryPhotos': galleryPhotos.toList(),
        'isDebug': isDebug.value,
        'isPremium': isPremium.value,
        'premiumExpiry': premiumExpiry.value != null
            ? Timestamp.fromDate(premiumExpiry.value!)
            : null,
        'boostActive': boostActive.value,
        'boostUntil': boostUntil.value != null
            ? Timestamp.fromDate(boostUntil.value!)
            : null,
        'isProfileComplete': isProfileComplete.value,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (dateOfBirth.value != null) {
        profileData['dateOfBirth'] = Timestamp.fromDate(dateOfBirth.value!);
      }

      // Update Firestore
      await _firestore.collection('users').doc(user.uid).update(profileData);

      // Update Firebase Auth display name
      if (fullNameController.text.trim() != user.displayName) {
        await user.updateDisplayName(fullNameController.text.trim());
        await user.reload();
      }

      // Update local values
      fullName.value = fullNameController.text.trim();
      phoneNumber.value = phoneNumberController.text.trim();
      age.value = parsedAge;
      heightCm.value = parsedHeight;
      city.value = cityController.text.trim();
      state.value = stateController.text.trim();
      country.value =
          countryController.text.trim().isNotEmpty ? countryController.text.trim() : 'India';
      education.value = educationController.text.trim();
      profession.value = professionController.text.trim();
      company.value = companyController.text.trim();
      incomeRange.value = incomeRangeController.text.trim();
      religion.value = religionController.text.trim();
      caste.value = casteController.text.trim();
      motherTongue.value = motherTongueController.text.trim();

      isSaving.value = false;
      print('🔵 [PROFILE] ✅ Profile saved successfully');

      Get.snackbar(
        'Success',
        'Profile updated successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    } catch (e, stackTrace) {
      isSaving.value = false;
      print('🔴 [PROFILE] Error saving profile: $e');
      print('🔴 [PROFILE] Stack trace: $stackTrace');
      
      Get.snackbar(
        'Error',
        'Failed to save profile: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    }
  }

  void setGender(String value) {
    gender.value = value;
  }

  Future<void> upgradeToPremium(int days) async {
    try {
      final User? user = _auth.currentUser;
      if (user == null) {
        Get.snackbar(
          'Error',
          'No user logged in',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      final now = DateTime.now();
      final expiry = now.add(Duration(days: days));

      isPremium.value = true;
      premiumExpiry.value = expiry;

      print(
          '🔵 [PROFILE] Upgrading to premium for $days days, until $expiry for user ${user.uid}');

      await _firestore.collection('users').doc(user.uid).update({
        'isPremium': true,
        'premiumExpiry': Timestamp.fromDate(expiry),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      Get.snackbar(
        'Premium Activated',
        'Premium active until ${expiry.day}-${expiry.month}-${expiry.year}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.amber.shade700,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    } catch (e, stackTrace) {
      isPremium.value = false;
      premiumExpiry.value = null;
      print('🔴 [PROFILE] Error upgrading to premium: $e');
      print('🔴 [PROFILE] Stack trace: $stackTrace');
      Get.snackbar(
        'Error',
        'Failed to upgrade to premium: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    }
  }

  Future<void> addGalleryPhoto() async {
    try {
      final User? user = _auth.currentUser;
      if (user == null) {
        Get.snackbar(
          'Error',
          'No user logged in',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppTheme.pureGold,
          colorText: Colors.white,
        );
        return;
      }

      if (galleryPhotos.length >= 6) {
        Get.snackbar(
          'Limit Reached',
          'You can upload up to 6 photos in your gallery.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppTheme.pureGold,
          colorText: Colors.white,
        );
        return;
      }

      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (image == null) return;

      // Determine the index for this photo (next available slot, 1-indexed for storage)
      final int index = galleryPhotos.length;
      final File imageFile = File(image.path);

      // Check if file exists before proceeding
      if (!imageFile.existsSync()) {
        Get.snackbar(
          'Error',
          'Selected image file does not exist',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      // Add local path immediately for instant preview
      // Ensure list is large enough to set at this index
      while (galleryPhotos.length <= index) {
        galleryPhotos.add('');
      }
      galleryPhotos[index] = imageFile.path;
      galleryPhotos.refresh();

      isSaving.value = true;

      try {
        // Use the new storage path structure: users/{uid}/photos/photo_{index+1}.jpg (1-indexed)
        final storageRef = FirebaseStorage.instance
            .ref()
            .child('users')
            .child(user.uid)
            .child('photos')
            .child('photo_${index + 1}.jpg');

        print('🔵 [PROFILE] Uploading gallery photo: ${image.path} to photo_${index + 1}.jpg');

        // Upload the file - use whenComplete to ensure upload completes before getting URL
        final uploadTask = storageRef.putFile(imageFile);
        
        // Wait for upload to complete using whenComplete
        final snapshot = await uploadTask.whenComplete(() => null);
        
        // Get download URL AFTER upload completes
        final downloadUrl = await snapshot.ref.getDownloadURL();

        // Replace local path with download URL
        galleryPhotos[index] = downloadUrl;
        galleryPhotos.refresh();

        // Update Firestore
        await _firestore.collection('users').doc(user.uid).update({
          'galleryPhotos': galleryPhotos.toList(),
          'updatedAt': FieldValue.serverTimestamp(),
        });

        // Initialize photo rating
        await initializePhotoRating(downloadUrl);

        // Force UI update
        galleryPhotos.refresh();

        isSaving.value = false;

        Get.snackbar(
          'Success',
          'Photo added to gallery',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppTheme.pureGold,
          colorText: Colors.white,
        );
      } catch (e, stackTrace) {
        // If upload fails, remove the local path and show error
        if (galleryPhotos.length > index && galleryPhotos[index] == imageFile.path) {
          galleryPhotos[index] = '';
          // Remove empty entries at the end
          while (galleryPhotos.isNotEmpty && galleryPhotos.last.isEmpty) {
            galleryPhotos.removeLast();
          }
        }
        galleryPhotos.refresh();
        isSaving.value = false;
        
        print('🔴 [PROFILE] Error uploading gallery photo: $e');
        print('🔴 [PROFILE] Stack trace: $stackTrace');
        
        Get.snackbar(
          'Upload Failed',
          'Failed to upload photo: ${e.toString()}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: const Duration(seconds: 4),
        );
      }
    } catch (e, stackTrace) {
      isSaving.value = false;
      print('🔴 [PROFILE] Error adding gallery photo: $e');
      print('🔴 [PROFILE] Stack trace: $stackTrace');
      Get.snackbar(
        'Error',
        'Failed to add photo: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> removeGalleryPhoto(String url) async {
    try {
      final User? user = _auth.currentUser;
      if (user == null) {
        Get.snackbar(
          'Error',
          'No user logged in',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      galleryPhotos.remove(url);

      await _firestore.collection('users').doc(user.uid).update({
        'galleryPhotos': galleryPhotos.toList(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Also remove from photos subcollection if exists
      try {
        final photosSnapshot = await _firestore
            .collection('users')
            .doc(user.uid)
            .collection('photos')
            .where('url', isEqualTo: url)
            .get();
        
        for (var doc in photosSnapshot.docs) {
          await doc.reference.delete();
        }
      } catch (e) {
        print('🔴 [PROFILE] Error removing photo from subcollection: $e');
      }

      // Force UI update
      galleryPhotos.refresh();

      Get.snackbar(
        'Photo Removed',
        'Photo removed from gallery. (Storage cleanup pending)',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.grey,
        colorText: Colors.white,
      );
    } catch (e, stackTrace) {
      print('🔴 [PROFILE] Error removing gallery photo: $e');
      print('🔴 [PROFILE] Stack trace: $stackTrace');
      Get.snackbar(
        'Error',
        'Failed to remove photo: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Get Top Rated Photos from all users
  Future<List<Map<String, dynamic>>> getTopRatedPhotos({int limit = 20}) async {
    try {
      // Get all photos from all users with ratings
      final photosQuery = await _firestore
          .collectionGroup('photos')
          .orderBy('totalPoints', descending: true)
          .limit(limit)
          .get();

      final List<Map<String, dynamic>> topPhotos = [];

      for (var doc in photosQuery.docs) {
        final data = doc.data();
        final photoUrl = data['url'] as String? ?? '';
        if (photoUrl.isEmpty) continue;

        // Get user info from the photo's parent document
        final userId = doc.reference.parent.parent?.id;
        if (userId == null) continue;

        final userDoc = await _firestore.collection('users').doc(userId).get();
        final userData = userDoc.data() ?? {};

        topPhotos.add({
          'photoId': doc.id,
          'userId': userId,
          'url': photoUrl,
          'likes': data['likes'] as int? ?? 0,
          'love': data['love'] as int? ?? 0,
          'diamond': data['diamond'] as int? ?? 0,
          'totalPoints': data['totalPoints'] as int? ?? 0,
          'userName': userData['fullName'] as String? ?? 'User',
          'userImage': userData['profileImageUrl'] as String? ?? '',
        });
      }

      return topPhotos;
    } catch (e) {
      print('🔴 [PROFILE] Error getting top rated photos: $e');
      return [];
    }
  }

  // Update photo rating (like, love, or diamond)
  Future<void> updatePhotoRating({
    required String userId,
    required String photoId,
    required String reactionType, // 'like', 'love', or 'diamond'
  }) async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) return;

      final photoRef = _firestore
          .collection('users')
          .doc(userId)
          .collection('photos')
          .doc(photoId);

      // Check if user already reacted (prevent duplicate reactions)
      final photoDoc = await photoRef.get();
      if (!photoDoc.exists) {
        print('🔴 [PROFILE] Photo not found: $photoId');
        return;
      }

      final data = photoDoc.data() ?? {};
      final reactedUsers = (data['reactedUsers'] as List<dynamic>?) ?? [];
      
      // Check if user already reacted
      if (reactedUsers.contains(currentUser.uid)) {
        Get.snackbar(
          'Already Reacted',
          'You have already reacted to this photo',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
        return;
      }

      // Get current counts
      int likes = data['likes'] as int? ?? 0;
      int love = data['love'] as int? ?? 0;
      int diamond = data['diamond'] as int? ?? 0;

      // Update based on reaction type
      switch (reactionType) {
        case 'like':
          likes++;
          break;
        case 'love':
          love++;
          break;
        case 'diamond':
          diamond++;
          break;
      }

      // Calculate total points: (1*likes + 3*love + 5*diamond)
      final totalPoints = (1 * likes) + (3 * love) + (5 * diamond);

      // Update Firestore
      await photoRef.update({
        'likes': likes,
        'love': love,
        'diamond': diamond,
        'totalPoints': totalPoints,
        'reactedUsers': FieldValue.arrayUnion([currentUser.uid]),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      print('🔵 [PROFILE] Photo rating updated: $reactionType');
    } catch (e) {
      print('🔴 [PROFILE] Error updating photo rating: $e');
      Get.snackbar(
        'Error',
        'Failed to update rating: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Initialize photo rating when photo is uploaded
  Future<void> initializePhotoRating(String photoUrl) async {
    try {
      final User? user = _auth.currentUser;
      if (user == null) return;

      // Check if photo already has rating initialized
      final photosSnapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('photos')
          .where('url', isEqualTo: photoUrl)
          .get();

      if (photosSnapshot.docs.isNotEmpty) {
        // Already initialized
        return;
      }

      // Create photo document with default ratings
      final photoId = DateTime.now().millisecondsSinceEpoch.toString();
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('photos')
          .doc(photoId)
          .set({
        'url': photoUrl,
        'likes': 0,
        'love': 0,
        'diamond': 0,
        'totalPoints': 0,
        'reactedUsers': <String>[],
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      print('🔵 [PROFILE] Photo rating initialized for: $photoUrl');
    } catch (e) {
      print('🔴 [PROFILE] Error initializing photo rating: $e');
    }
  }

  Future<void> toggleDebug(bool value) async {
    try {
      final User? user = _auth.currentUser;
      if (user == null) {
        Get.snackbar(
          'Error',
          'No user logged in',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      print('🔵 [PROFILE] Toggling debug mode to: $value for user: ${user.uid}');
      isDebug.value = value;

      await _firestore.collection('users').doc(user.uid).update({
        'isDebug': value,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      Get.snackbar(
        'Success',
        value ? 'Developer mode enabled' : 'Developer mode disabled',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    } catch (e, stackTrace) {
      isDebug.value = !value; // revert locally
      print('🔴 [PROFILE] Error toggling debug mode: $e');
      print('🔴 [PROFILE] Stack trace: $stackTrace');
      Get.snackbar(
        'Error',
        'Failed to update developer mode: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    }
  }

  Future<void> activateBoost() async {
    try {
      final User? user = _auth.currentUser;
      if (user == null) {
        Get.snackbar(
          'Error',
          'No user logged in',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      if (!isPremium.value) {
        Get.snackbar(
          'Premium Required',
          'Boost is available for premium members only.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.amber,
          colorText: Colors.white,
        );
        return;
      }

      final now = DateTime.now();
      final until = now.add(const Duration(hours: 24));

      boostActive.value = true;
      boostUntil.value = until;

      print(
          '🔵 [PROFILE] Activating boost until $until for user ${user.uid}');

      await _firestore.collection('users').doc(user.uid).update({
        'boostActive': true,
        'boostUntil': Timestamp.fromDate(until),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      Get.snackbar(
        'Boost Activated',
        'Your profile will be boosted for 24 hours.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppTheme.primaryColor,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    } catch (e, stackTrace) {
      boostActive.value = false;
      boostUntil.value = null;
      print('🔴 [PROFILE] Error activating boost: $e');
      print('🔴 [PROFILE] Stack trace: $stackTrace');
      Get.snackbar(
        'Error',
        'Failed to activate boost: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    }
  }

  Future<void> _checkPremiumExpiry(String uid) async {
    try {
      if (!isPremium.value || premiumExpiry.value == null) return;

      final now = DateTime.now();
      if (premiumExpiry.value!.isBefore(now)) {
        print('🟡 [PROFILE] Premium expired for user $uid');
        isPremium.value = false;
        premiumExpiry.value = null;
        await _firestore.collection('users').doc(uid).update({
          'isPremium': false,
          'premiumExpiry': null,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      print('🔴 [PROFILE] Error checking premium expiry: $e');
    }
  }

  Future<void> _checkBoostExpiry(String uid) async {
    try {
      if (!boostActive.value || boostUntil.value == null) return;

      final now = DateTime.now();
      if (boostUntil.value!.isBefore(now)) {
        print('🟡 [PROFILE] Boost expired for user $uid');
        boostActive.value = false;
        boostUntil.value = null;
        await _firestore.collection('users').doc(uid).update({
          'boostActive': false,
          'boostUntil': null,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      print('🔴 [PROFILE] Error checking boost expiry: $e');
    }
  }

  Future<void> selectDateOfBirth(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: dateOfBirth.value ?? DateTime.now().subtract(const Duration(days: 365 * 25)),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppTheme.pureGold,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != dateOfBirth.value) {
      dateOfBirth.value = picked;
      print('🔵 [PROFILE] Date of birth selected: $picked');
    }
  }
}

