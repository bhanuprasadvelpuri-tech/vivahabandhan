import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/profile_controller.dart';
import '../utils/app_theme.dart';
import '../utils/premium_utils.dart';
import 'premium_lock_modal.dart';

class TopRatedPhotosSection extends StatefulWidget {
  const TopRatedPhotosSection({super.key});

  @override
  State<TopRatedPhotosSection> createState() => _TopRatedPhotosSectionState();
}

class _TopRatedPhotosSectionState extends State<TopRatedPhotosSection> {
  final ProfileController _controller = Get.find<ProfileController>();
  List<Map<String, dynamic>> _topPhotos = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTopPhotos();
  }

  Future<void> _loadTopPhotos() async {
    setState(() => _isLoading = true);
    final photos = await _controller.getTopRatedPhotos(limit: 20);
    setState(() {
      _topPhotos = photos;
      _isLoading = false;
    });
  }

  void _handlePhotoTap(Map<String, dynamic> photo) {
    final isPremium = isUserPremium();
    
    if (!isPremium) {
      // Show premium lock modal
      Get.dialog(const PremiumLockModal());
      return;
    }

    // Premium users can view full image
    _showFullImage(photo['url'] as String);
  }

  void _showFullImage(String imageUrl) {
    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        child: Stack(
          children: [
            Center(
              child: InteractiveViewer(
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.contain,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Center(
                      child: CircularProgressIndicator(
                        value: loadingProgress.expectedTotalBytes != null
                            ? loadingProgress.cumulativeBytesLoaded /
                                loadingProgress.expectedTotalBytes!
                            : null,
                        color: AppTheme.pureGold,
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) => Container(
                    padding: const EdgeInsets.all(40),
                    color: Colors.black54,
                    child: const Icon(
                      Icons.broken_image,
                      color: Colors.white,
                      size: 64,
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 40,
              right: 20,
              child: IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                onPressed: () => Get.back(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: const Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppTheme.pureGold),
          ),
        ),
      );
    }

    if (_topPhotos.isEmpty) {
      return const SizedBox.shrink();
    }

    final displayPhotos = _topPhotos.take(4).toList();
    final hasMore = _topPhotos.length > 4;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.star,
                    color: AppTheme.pureGold,
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Top Rated Photos',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.pureGold,
                    ),
                  ),
                ],
              ),
              if (hasMore)
                TextButton(
                  onPressed: () => Get.toNamed('/top-rated-photos'),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'View All',
                        style: TextStyle(
                          color: AppTheme.pureGold,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.arrow_forward,
                        size: 18,
                        color: AppTheme.pureGold,
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Photo Grid - 2 rows, 3 columns (max 4 items)
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.85,
            ),
            itemCount: displayPhotos.length + (hasMore ? 1 : 0),
            itemBuilder: (context, index) {
              if (hasMore && index == displayPhotos.length) {
                // "View All" button
                return GestureDetector(
                  onTap: () => Get.toNamed('/top-rated-photos'),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppTheme.pureGold,
                        width: 1.5,
                      ),
                      boxShadow: AppTheme.cardShadow,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.arrow_forward,
                          color: AppTheme.textPrimary,
                          size: 32,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'View All',
                          style: TextStyle(
                            color: AppTheme.textPrimary,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final photo = displayPhotos[index];
              return _buildPhotoTile(photo);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoTile(Map<String, dynamic> photo) {
    final photoUrl = photo['url'] as String;
    final totalPoints = photo['totalPoints'] as int? ?? 0;
    final isPremium = isUserPremium();

    return GestureDetector(
      onTap: () => _handlePhotoTap(photo),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppTheme.pureGold,
            width: 1.5,
          ),
          boxShadow: AppTheme.cardShadow,
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Photo
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                photoUrl,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Center(
                    child: CircularProgressIndicator(
                      value: loadingProgress.expectedTotalBytes != null
                          ? loadingProgress.cumulativeBytesLoaded /
                              loadingProgress.expectedTotalBytes!
                          : null,
                      color: AppTheme.pureGold,
                      strokeWidth: 2,
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) => Container(
                  color: Colors.grey.shade200,
                  child: const Icon(
                    Icons.broken_image,
                    color: Colors.grey,
                    size: 32,
                  ),
                ),
              ),
            ),

            // Lock overlay for free users
            if (!isPremium)
              Container(
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Center(
                  child: Icon(
                    Icons.lock,
                    color: AppTheme.pureGold,
                    size: 32,
                  ),
                ),
              ),

            // Rating Badge
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  gradient: AppTheme.goldGradient,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.star,
                      size: 14,
                      color: AppTheme.textPrimary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '$totalPoints',
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

