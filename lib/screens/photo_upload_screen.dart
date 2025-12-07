import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:ui';
import '../controllers/profile_controller.dart';
import '../utils/app_theme.dart';
import '../utils/premium_utils.dart';
import '../widgets/premium_lock_modal.dart';

class PhotoUploadScreen extends StatefulWidget {
  const PhotoUploadScreen({super.key});

  @override
  State<PhotoUploadScreen> createState() => _PhotoUploadScreenState();
}

class _PhotoUploadScreenState extends State<PhotoUploadScreen> {
  final Map<int, bool> _uploadStates = {}; // Track upload state per photo
  final Map<int, double> _uploadProgress = {}; // Track upload progress per photo
  final Map<int, bool> _pressed = {}; // Track tap state for animation

  @override
  void initState() {
    super.initState();
    // Initialize pressed state for all 6 photo slots
    for (int i = 0; i < 6; i++) {
      _pressed[i] = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ProfileController controller = Get.find<ProfileController>();
    final currentUser = FirebaseAuth.instance.currentUser;

    return Scaffold(
      body: IgnorePointer(
        ignoring: false,
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF2193F3),
                Color(0xFF0969DA),
              ],
            ),
          ),
          child: SafeArea(
          child: Column(
            children: [
              // AppBar
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Get.back(),
                    ),
                    const Expanded(
                      child: Text(
                        'Upload Photos',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),

              // Content
              Expanded(
                child: Container(
                  margin: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: AppTheme.cardShadow,
                  ),
                  child: Column(
                    children: [
                      // Header Card - R2 Global Header Gradient
                      IgnorePointer(
                        ignoring: true,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                          decoration: BoxDecoration(
                            gradient: AppTheme.globalHeaderGradient,
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(AppTheme.headerRadius),
                              topRight: Radius.circular(AppTheme.headerRadius),
                            ),
                            boxShadow: AppTheme.maroonShadow,
                          ),
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.photo_library,
                                  color: AppTheme.primaryColor,
                                  size: 48,
                                ),
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'Upload Your Photos',
                                style: TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Obx(() => Text(
                                    'Minimum 5 photos required (${controller.galleryPhotos.length}/5)',
                                    style: TextStyle(
                                      fontSize: 15,
                                      color: controller.galleryPhotos.length >= 5
                                          ? Colors.white
                                          : Colors.white.withOpacity(0.9),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  )),
                            ],
                          ),
                        ),
                      ),

                      // Photo Grid - 3x2 Classic Wedding Album Layout
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Obx(() {
                            final photos = controller.galleryPhotos;
                            final totalSlots = 6; // Max 6 photos
                            final filledSlots = photos.length;
                            final emptySlots = totalSlots - filledSlots;

                            return GridView.builder(
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3, // 3 columns
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                childAspectRatio: 0.75, // Slightly taller for album feel
                              ),
                              itemCount: totalSlots,
                              itemBuilder: (context, index) {
                                if (index < filledSlots) {
                                  // Show uploaded photo
                                  final photoUrl = photos[index];
                                  return _buildPhotoCard(
                                    photoUrl: photoUrl,
                                    index: index + 1,
                                    controller: controller,
                                    isUploaded: true,
                                  );
                                } else {
                                  // Show empty slot
                                  return _buildPhotoCard(
                                    photoUrl: null,
                                    index: filledSlots + (index - filledSlots) + 1,
                                    controller: controller,
                                    isUploaded: false,
                                  );
                                }
                              },
                            );
                          }),
                        ),
                      ),

                      // Continue Button
                      Container(
                        padding: const EdgeInsets.all(20),
                        child: Obx(() {
                          final canContinue = controller.galleryPhotos.length >= 5;
                          return Container(
                            height: 56,
                            decoration: BoxDecoration(
                              gradient: (canContinue && !controller.isSaving.value)
                                  ? AppTheme.goldGradient
                                  : null,
                              color: (!canContinue || controller.isSaving.value)
                                  ? Colors.grey.shade300
                                  : null,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: (canContinue && !controller.isSaving.value)
                                  ? AppTheme.goldShadow
                                  : null,
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: canContinue && !controller.isSaving.value
                                    ? () => _handleContinue(controller)
                                    : null,
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  alignment: Alignment.center,
                                  child: controller.isSaving.value
                                      ? const SizedBox(
                                          height: 24,
                                          width: 24,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.5,
                                            valueColor: AlwaysStoppedAnimation<Color>(
                                                Colors.white),
                                          ),
                                        )
                                      : Text(
                                          canContinue
                                              ? 'Continue to Dashboard'
                                              : 'Upload at least 5 photos',
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
          ),
      ),
    );
  }

  Widget _buildPhotoCard({
    String? photoUrl,
    required int index,
    required ProfileController controller,
    required bool isUploaded,
  }) {
    final isPremium = isUserPremium();
    final isUploading = _uploadStates[index] ?? false;
    final progress = _uploadProgress[index] ?? 0.0;
    final isPressed = _pressed[index] ?? false;

    return GestureDetector(
      onTapDown: (_) {
        setState(() {
          _pressed[index] = true;
        });
      },
      onTapUp: (_) {
        setState(() {
          _pressed[index] = false;
        });
      },
      onTapCancel: () {
        setState(() {
          _pressed[index] = false;
        });
      },
      onTap: () async {
        await controller.addGalleryPhoto();
        controller.loadProfile();
      },
      child: AnimatedScale(
        scale: isPressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: Container(
          decoration: BoxDecoration(
            color: AppTheme.white,
            borderRadius: BorderRadius.circular(AppTheme.cardRadius),
            boxShadow: AppTheme.cardShadow,
            border: Border.all(
              color: AppTheme.primaryColor,
              width: 1.2,
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Photo or Placeholder
              ClipRRect(
                borderRadius: BorderRadius.circular(AppTheme.btnRadius),
                child: isUploaded && photoUrl != null
                    ? _buildPhotoImage(photoUrl, isPremium)
                    : _buildPhotoPlaceholder(index),
              ),

              // Premium Lock Overlay (blur + lock icon for non-premium)
              if (isUploaded && photoUrl != null && !isPremium)
                IgnorePointer(
                  ignoring: true,
                  child: Positioned.fill(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppTheme.btnRadius),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
                        child: Container(
                          color: Colors.black.withOpacity(0.1),
                        ),
                      ),
                    ),
                  ),
                ),

              // Lock Icon (top-right for non-premium)
              if (isUploaded && photoUrl != null && !isPremium)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD4AF37),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.lock,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                ),

              // Upload Progress Overlay
              if (isUploading)
                IgnorePointer(
                  ignoring: true,
                  child: Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(AppTheme.btnRadius),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(
                              value: progress > 0 ? progress / 100 : null,
                              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFD4AF37)),
                              strokeWidth: 3,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${progress.toStringAsFixed(0)}%',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

              // Success Checkmark or Retry Icon
              if (isUploaded && photoUrl != null && !isUploading)
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD4AF37),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.check_circle,
                      size: 20,
                      color: Colors.white,
                    ),
                  ),
                ),

              // Rating Bar (bottom-center aligned)
              if (isUploaded && photoUrl != null)
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: _buildRatingBar(photoUrl, controller, isPremium),
                ),

              // Bottom Overlay Strip with Bio-Data (for uploaded photos)
              if (isUploaded && photoUrl != null)
                IgnorePointer(
                  ignoring: true,
                  child: Positioned(
                    bottom: 40, // Above rating bar
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.4), // Semi-transparent black
                        borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(14),
                          bottomRight: Radius.circular(14),
                        ),
                      ),
                      child: Obx(() {
                        final name = controller.fullName.value;
                        final age = controller.age.value;
                        final height = controller.heightCm.value;
                        final city = controller.city.value;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (name.isNotEmpty)
                              Text(
                                name,
                                style: const TextStyle(
                                  color: AppTheme.primaryColor, // Gold text
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            if (age != null || height != null || city.isNotEmpty)
                              Row(
                                children: [
                                  if (age != null)
                                    Text(
                                      '$age yrs',
                                      style: TextStyle(
                                        color: AppTheme.pureGold.withOpacity(0.9), // Golden-cream text
                                        fontSize: 9,
                                      ),
                                    ),
                                  if (age != null && height != null) Text(' • ', style: TextStyle(color: AppTheme.textSecondary, fontSize: 9)),
                                  if (height != null)
                                    Text(
                                      '${height}cm',
                                      style: TextStyle(
                                        color: AppTheme.pureGold.withOpacity(0.9),
                                        fontSize: 9,
                                      ),
                                    ),
                                  if ((age != null || height != null) && city.isNotEmpty) Text(' • ', style: TextStyle(color: AppTheme.textSecondary, fontSize: 9)),
                                  if (city.isNotEmpty)
                                    Expanded(
                                      child: Text(
                                        city,
                                        style: TextStyle(
                                          color: AppTheme.pureGold.withOpacity(0.9),
                                          fontSize: 9,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                ],
                              ),
                          ],
                        );
                      }),
                    ),
                  ),
                ),


              // Remove button (for uploaded photos) - only if not premium locked
              if (isUploaded && photoUrl != null && isPremium)
                Positioned(
                  top: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap: () => controller.removeGalleryPhoto(photoUrl),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.close,
                        size: 16,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),

              // Add button (for empty slots)
              if (!isUploaded)
                Positioned.fill(
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () async {
                        await controller.addGalleryPhoto();
                        // Force refresh
                        controller.loadProfile();
                      },
                      borderRadius: BorderRadius.circular(AppTheme.btnRadius),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(AppTheme.btnRadius),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhotoImage(String photoUrl, bool isPremium) {
    final isNetwork = photoUrl.startsWith('http');
    
    // Simple fade-in animation without ticker
    return AnimatedOpacity(
      opacity: 1.0,
      duration: const Duration(milliseconds: 300),
      child: isNetwork
          ? Image.network(
              photoUrl,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Container(
                  color: Colors.grey.shade200,
                  child: Center(
                    child: CircularProgressIndicator(
                      value: loadingProgress.expectedTotalBytes != null
                          ? loadingProgress.cumulativeBytesLoaded /
                              loadingProgress.expectedTotalBytes!
                          : null,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                );
              },
              errorBuilder: (context, error, stackTrace) => Container(
                color: Colors.grey.shade200,
                child: const Icon(
                  Icons.broken_image,
                  color: Colors.grey,
                ),
              ),
            )
          : Image.file(
              File(photoUrl),
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              errorBuilder: (context, error, stackTrace) => Container(
                color: Colors.grey.shade200,
                child: const Icon(
                  Icons.broken_image,
                  color: Colors.grey,
                ),
              ),
            ),
    );
  }

  Widget _buildPhotoPlaceholder(int index) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor,
              shape: BoxShape.circle,
              boxShadow: AppTheme.goldShadow,
            ),
            child: Icon(
              Icons.add_photo_alternate,
              size: 36,
              color: AppTheme.burgundyGoldTint,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Photo $index',
            style: TextStyle(
              fontSize: 13,
              color: AppTheme.burgundyGoldTint,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingBar(String photoUrl, ProfileController controller, bool isPremium) {
    return FutureBuilder<Map<String, dynamic>>(
      future: _getPhotoRating(photoUrl, controller),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SizedBox.shrink();
        }
        
        final ratingData = snapshot.data!;
        final photoId = ratingData['photoId'] as String?;
        final userId = ratingData['userId'] as String?;
        
        if (photoId == null || userId == null) {
          return const SizedBox.shrink();
        }
        
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.6),
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(14),
              bottomRight: Radius.circular(14),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildRatingButton(
                emoji: '❤️',
                label: 'Like',
                onTap: () => _handleRating(userId, photoId, 'like', controller),
                enabled: true,
                isPremium: isPremium,
              ),
              const SizedBox(width: 8),
              _buildRatingButton(
                emoji: '💛',
                label: 'Love',
                onTap: () => _handleRating(userId, photoId, 'love', controller),
                enabled: isPremium,
                isPremium: isPremium,
              ),
              const SizedBox(width: 8),
              _buildRatingButton(
                emoji: '💎',
                label: 'Diamond',
                onTap: () => _handleRating(userId, photoId, 'diamond', controller),
                enabled: isPremium,
                isPremium: isPremium,
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _handleContinue(ProfileController controller) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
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

      // Mark profile as complete
      await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
        'isProfileComplete': true,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      print('🔵 [PHOTO] Profile marked as complete for user: ${user.uid}');

      // Navigate to Home Dashboard
      Get.offAllNamed('/home');
    } catch (e) {
      print('🔴 [PHOTO] Error marking profile complete: $e');
      Get.snackbar(
        'Error',
        'Failed to complete profile. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppTheme.pureGold,
        colorText: Colors.white,
      );
    }
  }

  Future<Map<String, dynamic>> _getPhotoRating(String photoUrl, ProfileController controller) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return {};

      final photosSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('photos')
          .where('url', isEqualTo: photoUrl)
          .limit(1)
          .get();

      if (photosSnapshot.docs.isEmpty) {
        return {};
      }

      final doc = photosSnapshot.docs.first;
      return {
        'photoId': doc.id,
        'userId': user.uid,
      };
    } catch (e) {
      print('🔴 [PHOTO] Error getting photo rating: $e');
      return {};
    }
  }

  Widget _buildRatingButton({
    required String emoji,
    required String label,
    required VoidCallback onTap,
    required bool enabled,
    required bool isPremium,
  }) {
    return StatefulBuilder(
      builder: (context, setState) {
        double scale = 1.0;
        return GestureDetector(
          onTapDown: enabled ? (_) {
            setState(() => scale = 0.9);
          } : null,
          onTapUp: enabled ? (_) {
            setState(() => scale = 1.0);
            onTap();
          } : null,
          onTapCancel: enabled ? () {
            setState(() => scale = 1.0);
          } : null,
          child: AnimatedScale(
            scale: scale,
            duration: const Duration(milliseconds: 100),
            curve: Curves.easeOut,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: enabled
                        ? const Color(0xFFD4AF37).withOpacity(0.3)
                        : Colors.grey.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: enabled ? const Color(0xFFD4AF37) : Colors.grey,
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        emoji,
                        style: const TextStyle(fontSize: 18),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        label,
                        style: TextStyle(
                          color: enabled ? Colors.white : Colors.grey.shade400,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                // Premium lock overlay for non-premium users on premium-only buttons
                if (!enabled && !isPremium && (label == 'Love' || label == 'Diamond'))
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.lock,
                          size: 14,
                          color: Color(0xFFD4AF37),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _handleRating(
    String userId,
    String photoId,
    String reactionType,
    ProfileController controller,
  ) async {
    final isPremium = isUserPremium();
    
    if (reactionType != 'like' && !isPremium) {
      Get.dialog(PremiumLockModal(
        title: 'Premium Required',
        message: 'Love and Diamond reactions are available only for Premium members.\n\nUpgrade to unlock all reactions!',
      ));
      return;
    }

    await controller.updatePhotoRating(
      userId: userId,
      photoId: photoId,
      reactionType: reactionType,
    );

    // Refresh the photo card by reloading profile
    controller.loadProfile();
  }
}
