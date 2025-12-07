import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../controllers/email_auth_controller.dart';
import '../controllers/message_controller.dart';
import '../controllers/profile_controller.dart';
import '../utils/app_theme.dart';
import '../widgets/top_rated_photos_section.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DateTime? _lastBackPressed;

  @override
  void initState() {
    super.initState();
    // Check profile completion on load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkProfileCompletion();
    });
  }

  Future<bool> _onWillPop() async {
    final now = DateTime.now();
    if (_lastBackPressed == null ||
        now.difference(_lastBackPressed!) > const Duration(seconds: 2)) {
      _lastBackPressed = now;
      Get.snackbar(
        'Press again to exit',
        '',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
        backgroundColor: Colors.grey.shade800,
        colorText: Colors.white,
      );
      return false;
    }
    return true;
  }

  Future<void> _checkProfileCompletion() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (!userDoc.exists) {
        Get.offAllNamed('/biodata');
        return;
      }

      final data = userDoc.data() ?? {};
      final termsAccepted = data['termsAccepted'] as bool? ?? false;
      final isProfileComplete = data['isProfileComplete'] as bool? ?? false;

      // NEW FLOW: Biodata → Terms → Photo Upload
      final hasBiodata = data['fullName'] != null &&
          data['age'] != null &&
          data['heightCm'] != null &&
          data['education'] != null &&
          data['profession'] != null &&
          data['city'] != null;
      final galleryPhotos = data['galleryPhotos'] as List? ?? [];
      final hasPhotos = galleryPhotos.length >= 5;

      if (!hasBiodata) {
        Get.offAllNamed('/biodata');
      } else if (!termsAccepted) {
        Get.offAllNamed('/terms');
      } else if (!hasPhotos) {
        Get.offAllNamed('/photo-upload');
      }
    } catch (e) {
      print('🔴 [HOME] Error checking profile completion: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final User? user = FirebaseAuth.instance.currentUser;
    final EmailAuthController authController =
        Get.isRegistered<EmailAuthController>()
            ? Get.find<EmailAuthController>()
            : Get.put(EmailAuthController());
    final ProfileController profileController =
        Get.isRegistered<ProfileController>()
            ? Get.find<ProfileController>()
            : Get.put(ProfileController());
    final size = MediaQuery.of(context).size;
    final String userEmail = user?.email ?? '';
    final bool isAdminEmail =
        userEmail.contains('admin') ||
        userEmail == 'kingbhanuprasad369@gmail.com' ||
        userEmail == 'aravindprojectsap@gmail.com';

    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        body: Container(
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
          child: CustomScrollView(
        slivers: [
          // Clean AppBar
          SliverAppBar(
            expandedHeight: 200,
            floating: false,
            pinned: true,
            backgroundColor: Colors.transparent,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text(
                'Vivaha Bandhan',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 20,
                ),
              ),
              background: Container(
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
                  child: Padding(
                    padding: const EdgeInsets.only(top: 40, bottom: 16),
                    child: Column(
                      children: [
                        const Spacer(),
                        // Profile Avatar
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppTheme.primaryColor,
                            border: Border.all(
                              color: AppTheme.primaryColor,
                              width: 3,
                            ),
                            boxShadow: AppTheme.goldShadow,
                          ),
                          child: user?.photoURL != null
                              ? ClipOval(
                                  child: Image.network(
                                    user!.photoURL!,
                                    fit: BoxFit.cover,
                                  ),
                                )
                              : Icon(
                                  Icons.person,
                                  size: 40,
                                  color: Colors.white,
                                ),
                        ),
                        const SizedBox(height: 12),
                        if (user != null)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                FirebaseAuth.instance.currentUser
                                        ?.displayName ??
                                    'User',
                                style: TextStyle(
                                  color: AppTheme.textPrimary,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Obx(
                                () => profileController.isPremium.value
                                    ? Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppTheme.primaryColor,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          boxShadow: AppTheme.goldShadow,
                                        ),
                                        child: const Text(
                                          'PREMIUM',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      )
                                    : const SizedBox.shrink(),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: Icon(Icons.notifications_outlined),
                color: AppTheme.primaryColor,
                onPressed: () {
                  Get.snackbar(
                    'Notifications',
                    'No new notifications',
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: AppTheme.primaryColor,
                    colorText: Colors.white,
                  );
                },
              ),
            ],
          ),

          // Body Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  
                  // Welcome Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppTheme.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppTheme.primaryColor.withOpacity(0.3),
                        width: 1.5,
                      ),
                      boxShadow: AppTheme.cardShadow,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                gradient: AppTheme.globalHeaderGradient,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.waving_hand,
                                color: Colors.white,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Welcome Back!',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (user != null) ...[
                          Text(
                            user.email ?? 'No email',
                            style: TextStyle(
                              fontSize: 16,
                              color: AppTheme.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Ready to find your perfect match?',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppTheme.textSecondary.withOpacity(0.8),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Top Rated Photos Section
                  const TopRatedPhotosSection(),
                  const SizedBox(height: 32),

                  // Action Buttons
                  Text(
                    'Quick Actions',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Profile Button
                  _buildActionCard(
                    context: context,
                    icon: Icons.person_outline,
                    title: 'My Profile',
                    subtitle: 'View and edit your profile',
                    color: AppTheme.primaryColor,
                    onTap: () {
                      Get.toNamed('/profile');
                    },
                  ),
                  const SizedBox(height: 16),
                  
                  // Chat Button
                  _buildActionCard(
                    context: context,
                    icon: Icons.chat_bubble_outline,
                    title: 'Messages',
                    subtitle: 'Chat with your matches',
                    color: AppTheme.primaryColor,
                    onTap: () {
                      Get.toNamed('/messages');
                    },
                  ),
                  const SizedBox(height: 16),

                  // Find Matches Button
                  _buildActionCard(
                    context: context,
                    icon: Icons.favorite_outline,
                    title: 'Find Matches',
                    subtitle: 'Discover potential matches',
                    color: AppTheme.primaryColor,
                    onTap: () {
                      Get.toNamed('/users');
                    },
                  ),
                  const SizedBox(height: 16),

                  // Upgrade to Premium banner (for non-premium users)
                  Obx(() {
                    if (profileController.isPremium.value) {
                      return const SizedBox.shrink();
                    }
                    return InkWell(
                      onTap: () => Get.toNamed('/premium'),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: AppTheme.goldShadow,
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.star, color: Colors.white),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: const [
                                  Text(
                                    'Upgrade to Premium',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'Unlock unlimited chat, contact view, advanced filters and more.',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.arrow_forward_ios,
                              size: 16,
                              color: Colors.white,
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 16),

                  // Developer Mode Switch (only for admin emails)
                  if (isAdminEmail) ...[
                    Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 2,
                      child: Obx(
                        () => SwitchListTile(
                          title: const Text(
                            'Developer Mode',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: const Text(
                            'Enable extra developer options',
                          ),
                          value: profileController.isDebug.value,
                          activeColor: AppTheme.primaryColor,
                          onChanged: (value) {
                            profileController.toggleDebug(value);
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Dev-only buttons
                  if (isAdminEmail)
                    Obx(() {
                      if (!profileController.isDebug.value) {
                        return const SizedBox.shrink();
                      }
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Developer Tools',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey.shade800,
                                ),
                          ),
                          const SizedBox(height: 12),
                          _buildActionCard(
                            context: context,
                            icon: Icons.bug_report_outlined,
                            title: 'Dev: Start Test Chat',
                            subtitle: 'Quickly start a test chat',
                            color: AppTheme.primaryColor,
                            onTap: () async {
                              try {
                                final messageController =
                                    Get.isRegistered<MessageController>()
                                        ? Get.find<MessageController>()
                                        : Get.put(MessageController());

                                final currentUser =
                                    FirebaseAuth.instance.currentUser;
                                if (currentUser == null) {
                                  Get.snackbar(
                                    'Error',
                                    'Not logged in',
                                    snackPosition: SnackPosition.BOTTOM,
                                    backgroundColor: AppTheme.primaryColor,
                                    colorText: Colors.white,
                                  );
                                  return;
                                }

                                print(
                                    '🔵 [HOME] (DEV) Fetching test user from Firestore...');
                                final usersSnapshot = await FirebaseFirestore
                                    .instance
                                    .collection('users')
                                    .limit(10)
                                    .get();

                                String? testUserId;
                                for (var doc in usersSnapshot.docs) {
                                  if (doc.id != currentUser.uid) {
                                    testUserId = doc.id;
                                    break;
                                  }
                                }

                                if (testUserId == null) {
                                  Get.snackbar(
                                    'Info',
                                    'No other users found. Create another account to test chat.',
                                    snackPosition: SnackPosition.BOTTOM,
                                    backgroundColor: Colors.orange,
                                    colorText: Colors.white,
                                  );
                                  return;
                                }

                                print(
                                    '🔵 [HOME] (DEV) Starting test chat with user: $testUserId');
                                await messageController
                                    .initializeChatRoom(testUserId);
                                Get.toNamed('/chat');
                              } catch (e) {
                                print(
                                    '🔴 [HOME] (DEV) Error starting test chat: $e');
                                Get.snackbar(
                                  'Error',
                                  'Failed to start test chat: ${e.toString()}',
                                  snackPosition: SnackPosition.BOTTOM,
                                  backgroundColor: Colors.red,
                                  colorText: Colors.white,
                                );
                              }
                            },
                          ),
                          const SizedBox(height: 16),
                        ],
                      );
                    }),
                  
                  // Logout Button
                  _buildActionCard(
                    context: context,
                    icon: Icons.logout,
                    title: 'Logout',
                    subtitle: 'Sign out from your account',
                    color: AppTheme.primaryColor,
                    onTap: () {
                      _showLogoutDialog(context, authController);
                    },
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppTheme.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppTheme.pureGold.withOpacity(0.2),
              width: 1.5,
            ),
            boxShadow: AppTheme.cardShadow,
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor,
                    borderRadius: BorderRadius.circular(AppTheme.btnRadius),
                  ),
                child: Icon(
                  icon,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 14,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: 18,
                color: AppTheme.primaryColor,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLogoutDialog(
    BuildContext context,
    EmailAuthController authController,
  ) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Logout',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: const Text('Are you sure you want to logout?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancel',
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                authController.signOut();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );
  }
}
