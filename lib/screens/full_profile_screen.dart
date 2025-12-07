import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../controllers/message_controller.dart';
import '../utils/premium_utils.dart';
import '../utils/app_theme.dart';

class FullProfileScreen extends StatelessWidget {
  const FullProfileScreen({super.key});

  String _safeString(dynamic value, {String fallback = 'Not specified'}) {
    if (value == null) return fallback;
    if (value is String && value.trim().isEmpty) return fallback;
    return value.toString();
  }

  @override
  Widget build(BuildContext context) {
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    final String? userId = args['userId'] as String?;
    final currentUser = FirebaseAuth.instance.currentUser;

    if (userId == null || userId.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Profile'),
        ),
        body: const Center(
          child: Text('Invalid profile reference'),
        ),
      );
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text(
                'Profile Details',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
              background: Container(
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor,
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(userId)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                if (!snapshot.hasData || !snapshot.data!.exists) {
                  return const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(
                      child: Text('Profile not found'),
                    ),
                  );
                }

                final data = snapshot.data!.data()!;

                final fullName = _safeString(data['fullName'], fallback: 'Unknown');
                final age = data['age'] is int ? data['age'].toString() : null;
                final gender = _safeString(data['gender']);
                final city = _safeString(data['city']);
                final state = _safeString(data['state']);
                final country = _safeString(data['country'], fallback: 'India');
                final bio = _safeString(data['bio'], fallback: 'No bio added yet.');
                final maritalStatus =
                    _safeString(data['maritalStatus'], fallback: 'Not specified');
                final heightCm =
                    data['heightCm'] is int ? '${data['heightCm']} cm' : 'Not specified';
                final education = _safeString(data['education']);
                final profession = _safeString(data['profession']);
                final company = _safeString(data['company']);
                final incomeRange = _safeString(data['incomeRange']);
                final religion = _safeString(data['religion']);
                final caste = _safeString(data['caste']);
                final motherTongue = _safeString(data['motherTongue']);
                final familyDetails =
                    _safeString(data['familyDetails'], fallback: 'Not specified');

                List<String> gallery = [];
                try {
                  final raw = data['galleryPhotos'];
                  if (raw is List) {
                    gallery = raw.whereType<String>().toList();
                  }
                } catch (_) {}

                final profileImageUrl =
                    (data['profileImageUrl'] as String?) ?? '';

                return Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 12),
                      Center(
                        child: Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                AppTheme.pureGold,
                                AppTheme.burgundyGoldTint,
                              ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.pureGold.withOpacity(0.3),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: profileImageUrl.isNotEmpty
                              ? ClipOval(
                                  child: Image.network(
                                    profileImageUrl,
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (context, error, stackTrace) =>
                                            const Icon(
                                      Icons.person,
                                      size: 60,
                                      color: Colors.white,
                                    ),
                                  ),
                                )
                              : const Icon(
                                  Icons.person,
                                  size: 60,
                                  color: Colors.white,
                                ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Center(
                        child: Text(
                          fullName,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Center(
                        child: Text(
                          [
                            if (age != null) '$age yrs',
                            gender,
                            city != 'Not specified' ? city : null,
                          ].whereType<String>().join(' • '),
                          style: TextStyle(
                            color: Colors.grey.shade700,
                            fontSize: 14,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // About
                      _SectionCard(
                        title: 'About',
                        child: Text(
                          bio,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade800,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Basic Details
                      _SectionCard(
                        title: 'Basic Details',
                        child: Column(
                          children: [
                            _infoRow('Age', age ?? 'Not specified'),
                            _infoRow('Height', heightCm),
                            _infoRow('Marital Status', maritalStatus),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Location
                      _SectionCard(
                        title: 'Location',
                        child: Column(
                          children: [
                            _infoRow('City', city),
                            _infoRow('State', state),
                            _infoRow('Country', country),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Education & Career
                      _SectionCard(
                        title: 'Education & Career',
                        child: Column(
                          children: [
                            _infoRow('Education', education),
                            _infoRow('Profession', profession),
                            _infoRow('Company', company),
                            _infoRow('Income Range', incomeRange),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Family
                      _SectionCard(
                        title: 'Family',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _infoRow('Religion', religion),
                            _infoRow('Caste', caste),
                            _infoRow('Mother Tongue', motherTongue),
                            const SizedBox(height: 8),
                            Text(
                              'Family Details',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: Colors.grey.shade800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              familyDetails,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Gallery
                      if (gallery.isNotEmpty)
                        _SectionCard(
                          title: 'Photo Gallery',
                          child: SizedBox(
                            height: 90,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: gallery.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: 10),
                              itemBuilder: (context, index) {
                                final url = gallery[index];
                                return ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.network(
                                    url,
                                    width: 90,
                                    height: 90,
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (context, error, stackTrace) =>
                                            Container(
                                      width: 90,
                                      height: 90,
                                      color: Colors.grey.shade200,
                                      child: const Icon(
                                        Icons.broken_image,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),

                      if (currentUser != null &&
                          currentUser.uid == userId &&
                          gallery.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(
                            'Add more photos from the profile edit screen to make your biodata stand out.',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ),

                      const SizedBox(height: 32),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(
        context: context,
        currentUser: currentUser,
        profileUserId: userId,
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade800,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: Colors.grey.shade800,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar({
    required BuildContext context,
    required User? currentUser,
    required String profileUserId,
  }) {
    final theme = Theme.of(context);

    if (currentUser == null) {
      return SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Get.snackbar(
                  'Login Required',
                  'Please log in to send chat requests or view phone numbers.',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.red,
                  colorText: Colors.white,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.pureGold,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'Login to Connect',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      );
    }

    // If viewing own profile → only "Edit My Profile"
    if (currentUser.uid == profileUserId) {
      return SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Get.back();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.pureGold,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'Edit My Profile',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      );
    }

    final String currentUserId = currentUser.uid;

    // Streams for chatRequests in both directions
    final outgoingStream = FirebaseFirestore.instance
        .collection('chatRequests')
        .where('fromUserId', isEqualTo: currentUserId)
        .where('toUserId', isEqualTo: profileUserId)
        .orderBy('createdAt', descending: true)
        .snapshots();

    final incomingStream = FirebaseFirestore.instance
        .collection('chatRequests')
        .where('fromUserId', isEqualTo: profileUserId)
        .where('toUserId', isEqualTo: currentUserId)
        .orderBy('createdAt', descending: true)
        .snapshots();

    return SafeArea(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: outgoingStream,
          builder: (context, outgoingSnap) {
            return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: incomingStream,
              builder: (context, incomingSnap) {
                String status = 'none';
                Timestamp? latestCreatedAt;

                void considerDocs(
                    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs) {
                  for (final doc in docs) {
                    final data = doc.data();
                    final ts = data['createdAt'];
                    final createdAt = ts is Timestamp
                        ? ts
                        : Timestamp.fromMillisecondsSinceEpoch(0);
                    if (latestCreatedAt == null ||
                        createdAt.toDate().isAfter(latestCreatedAt!.toDate())) {
                      latestCreatedAt = createdAt;
                      status = (data['status'] as String?) ?? 'pending';
                    }
                  }
                }

                if (outgoingSnap.hasData) {
                  considerDocs(outgoingSnap.data!.docs);
                }
                if (incomingSnap.hasData) {
                  considerDocs(incomingSnap.data!.docs);
                }

                final bool isAccepted = status == 'accepted';
                final bool isPending = status == 'pending';
                final bool isRejected = status == 'rejected';

                // Primary button label & handler
                String primaryLabel;
                VoidCallback? primaryOnPressed;

                if (isPending) {
                  primaryLabel = 'Request Pending';
                  primaryOnPressed = null;
                } else if (isAccepted) {
                  primaryLabel = 'Chat Now';
                  primaryOnPressed = () async {
                    try {
                      final MessageController messageController =
                          Get.isRegistered<MessageController>()
                              ? Get.find<MessageController>()
                              : Get.put(MessageController());
                      await messageController.initializeChatRoom(profileUserId);
                      Get.toNamed('/chat');
                    } catch (e, stackTrace) {
                      print('🔴 [FULL_PROFILE] Error opening chat: $e\n$stackTrace');
                      Get.snackbar(
                        'Error',
                        'Failed to open chat. Please try again.',
                        snackPosition: SnackPosition.BOTTOM,
                        backgroundColor: Colors.red,
                        colorText: Colors.white,
                      );
                    }
                  };
                } else {
                  // none or rejected → allow sending (new) request with premium gating
                  primaryLabel = isRejected ? 'Send New Request' : 'Request to Chat';
                  primaryOnPressed = () async {
                    final bool premium = isUserPremium();
                    if (!premium) {
                      Get.defaultDialog(
                        title: 'Premium Feature',
                        middleText:
                            'Chat requests are a Premium feature. Upgrade to send chat requests.',
                        textConfirm: 'Upgrade Now',
                        textCancel: 'Cancel',
                        confirmTextColor: Colors.white,
                        buttonColor: AppTheme.pureGold,
                        onConfirm: () {
                          Get.back();
                          Get.toNamed('/premium');
                        },
                      );
                      return;
                    }

                    try {
                      await FirebaseFirestore.instance
                          .collection('chatRequests')
                          .add({
                        'fromUserId': currentUserId,
                        'toUserId': profileUserId,
                        'status': 'pending',
                        'createdAt': Timestamp.now(),
                      });
                      Get.snackbar(
                        'Chat Request Sent',
                        'Your chat request has been sent.',
                        snackPosition: SnackPosition.BOTTOM,
                        backgroundColor: Colors.green,
                        colorText: Colors.white,
                      );
                    } catch (e, stackTrace) {
                      print(
                          '🔴 [FULL_PROFILE] Error sending chat request: $e\n$stackTrace');
                      Get.snackbar(
                        'Error',
                        'Failed to send chat request. Please try again.',
                        snackPosition: SnackPosition.BOTTOM,
                        backgroundColor: Colors.red,
                        colorText: Colors.white,
                      );
                    }
                  };
                }

                return Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: primaryOnPressed,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.pureGold,
                          foregroundColor: Colors.white,
                          elevation: primaryOnPressed == null ? 0 : 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(
                          primaryLabel,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: OutlinedButton(
                        onPressed: () async {
                          // View Phone Number with premium + accepted gating
                          try {
                            final bool premium = isUserPremium();
                            if (!premium) {
                              Get.defaultDialog(
                                title: 'Premium Feature',
                                middleText:
                                    'This is a Premium feature. Upgrade to view phone numbers.',
                                textConfirm: 'Upgrade Now',
                                textCancel: 'Cancel',
                                confirmTextColor: Colors.white,
                                buttonColor: AppTheme.pureGold,
                                onConfirm: () {
                                  Get.back();
                                  Get.toNamed('/premium');
                                },
                              );
                              return;
                            }

                            if (!isAccepted) {
                              Get.snackbar(
                                'Approval Required',
                                'You must get approval before viewing phone number.',
                                snackPosition: SnackPosition.BOTTOM,
                                backgroundColor: Colors.orange,
                                colorText: Colors.white,
                              );
                              return;
                            }

                            final doc = await FirebaseFirestore.instance
                                .collection('users')
                                .doc(profileUserId)
                                .get();
                            final phoneNumber =
                                (doc.data()?['phoneNumber'] as String?) ?? '';

                            if (phoneNumber.isEmpty) {
                              Get.snackbar(
                                'Info',
                                'Phone number not available',
                                snackPosition: SnackPosition.BOTTOM,
                                backgroundColor: Colors.orange,
                                colorText: Colors.white,
                              );
                              return;
                            }

                            await showModalBottomSheet(
                              context: context,
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(20),
                                ),
                              ),
                              builder: (ctx) {
                                return Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(Icons.call,
                                              color: AppTheme.pureGold),
                                          SizedBox(width: 8),
                                          Text(
                                            'Phone Number',
                                            style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        '☎ $phoneNumber',
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        'Please use contact details respectfully and responsibly.',
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                    ],
                                  ),
                                );
                              },
                            );
                          } catch (e, stackTrace) {
                            print(
                                '🔴 [FULL_PROFILE] Error viewing phone number: $e\n$stackTrace');
                            Get.snackbar(
                              'Error',
                              'Failed to show phone number. Please try again.',
                              snackPosition: SnackPosition.BOTTOM,
                              backgroundColor: Colors.red,
                              colorText: Colors.white,
                            );
                          }
                        },
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: AppTheme.pureGold),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(
                          'View Phone Number',
                          style: TextStyle(
                            color: AppTheme.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _SectionCard({
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}


