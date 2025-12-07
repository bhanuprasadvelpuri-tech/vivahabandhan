import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../controllers/message_controller.dart';
import '../utils/premium_utils.dart';
import '../utils/app_theme.dart';

class UsersListScreen extends StatefulWidget {
  const UsersListScreen({super.key});

  @override
  State<UsersListScreen> createState() => _UsersListScreenState();
}

class _UsersListScreenState extends State<UsersListScreen> {
  int? _minAge;
  int? _maxAge;
  String _cityFilter = '';
  String _genderFilter = '';
  bool _filtersApplied = false;

  @override
  Widget build(BuildContext context) {
    final MessageController messageController =
        Get.isRegistered<MessageController>()
            ? Get.find<MessageController>()
            : Get.put(MessageController());
    final currentUser = FirebaseAuth.instance.currentUser;
    final currentUserId = currentUser?.uid;
    final bool premium = isUserPremium();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Gradient AppBar
          SliverAppBar(
            expandedHeight: 140,
            floating: false,
            pinned: true,
            actions: [
              IconButton(
                icon: const Icon(Icons.filter_alt_outlined),
                tooltip: 'Advanced Search',
                onPressed: () async {
                  print('🔵 [PREMIUM] Advanced Search tapped');
                  if (!premium) {
                    Get.defaultDialog(
                      title: 'Premium Feature',
                      middleText:
                          'Advanced Search is a Premium feature. Upgrade to unlock filters.',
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
                    await showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(20),
                        ),
                      ),
                      builder: (ctx) {
                        int tempMinAge = _minAge ?? 21;
                        int tempMaxAge = _maxAge ?? 40;
                        String tempCity = _cityFilter;
                        String tempGender = _genderFilter;
                        return StatefulBuilder(
                          builder: (context, setModalState) {
                            return Padding(
                              padding: MediaQuery.of(context).viewInsets +
                                  const EdgeInsets.all(20),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(Icons.filter_alt_outlined,
                                          color: AppTheme.pureGold),
                                      SizedBox(width: 8),
                                      Text(
                                        'Advanced Search Filters',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),

                                  // Age range
                                  const Text(
                                    'Age Range',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const Text('Min Age'),
                                            DropdownButton<int>(
                                              value: tempMinAge,
                                              isExpanded: true,
                                              items: List.generate(
                                                43,
                                                (index) => 18 + index,
                                              )
                                                  .map(
                                                    (age) =>
                                                        DropdownMenuItem<int>(
                                                      value: age,
                                                      child: Text('$age'),
                                                    ),
                                                  )
                                                  .toList(),
                                              onChanged: (value) {
                                                if (value == null) return;
                                                setModalState(() {
                                                  tempMinAge = value;
                                                  if (tempMaxAge < tempMinAge) {
                                                    tempMaxAge = tempMinAge;
                                                  }
                                                });
                                              },
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const Text('Max Age'),
                                            DropdownButton<int>(
                                              value: tempMaxAge,
                                              isExpanded: true,
                                              items: List.generate(
                                                43,
                                                (index) => 18 + index,
                                              )
                                                  .map(
                                                    (age) =>
                                                        DropdownMenuItem<int>(
                                                      value: age,
                                                      child: Text('$age'),
                                                    ),
                                                  )
                                                  .toList(),
                                              onChanged: (value) {
                                                if (value == null) return;
                                                setModalState(() {
                                                  tempMaxAge = value;
                                                  if (tempMinAge > tempMaxAge) {
                                                    tempMinAge = tempMaxAge;
                                                  }
                                                });
                                              },
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),

                                  // City
                                  const Text(
                                    'City',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  TextField(
                                    decoration: const InputDecoration(
                                      hintText: 'Enter city',
                                    ),
                                    controller: TextEditingController(
                                      text: tempCity,
                                    ),
                                    onChanged: (val) {
                                      setModalState(() {
                                        tempCity = val;
                                      });
                                    },
                                  ),
                                  const SizedBox(height: 16),

                                  // Gender
                                  const Text(
                                    'Gender',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  DropdownButtonFormField<String>(
                                    value: tempGender.isEmpty
                                        ? null
                                        : tempGender,
                                    items: const [
                                      DropdownMenuItem(
                                        value: 'Male',
                                        child: Text('Male'),
                                      ),
                                      DropdownMenuItem(
                                        value: 'Female',
                                        child: Text('Female'),
                                      ),
                                      DropdownMenuItem(
                                        value: 'Other',
                                        child: Text('Other'),
                                      ),
                                    ],
                                    onChanged: (val) {
                                      setModalState(() {
                                        tempGender = val ?? '';
                                      });
                                    },
                                    decoration: const InputDecoration(
                                      hintText: 'Select gender (optional)',
                                    ),
                                  ),
                                  const SizedBox(height: 20),

                                  Row(
                                    children: [
                                      Expanded(
                                        child: ElevatedButton(
                                          onPressed: () {
                                            print(
                                                '🔵 [PREMIUM] Advanced search applied');
                                            setState(() {
                                              _minAge = tempMinAge;
                                              _maxAge = tempMaxAge;
                                              _cityFilter = tempCity.trim();
                                              _genderFilter = tempGender;
                                              _filtersApplied = true;
                                            });
                                            Navigator.of(ctx).pop();
                                          },
                                          child: const Text('Apply Filters'),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: OutlinedButton(
                                          onPressed: () {
                                            print(
                                                '🟡 [PREMIUM] Advanced search cleared');
                                            setState(() {
                                              _minAge = null;
                                              _maxAge = null;
                                              _cityFilter = '';
                                              _genderFilter = '';
                                              _filtersApplied = false;
                                            });
                                            Navigator.of(ctx).pop();
                                          },
                                          child: const Text('Clear Filters'),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                ],
                              ),
                            );
                          },
                        );
                      },
                    );
                  } catch (e, stackTrace) {
                    print(
                        '🔴 [PREMIUM] Error opening advanced search: $e\n$stackTrace');
                    Get.snackbar(
                      'Error',
                      'Failed to open advanced search. Please try again.',
                      snackPosition: SnackPosition.BOTTOM,
                      backgroundColor: Colors.red,
                      colorText: Colors.white,
                    );
                  }
                },
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              title: const Text(
                'Find Matches',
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

          // Users List
          SliverToBoxAdapter(
            child: currentUserId == null
                ? Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 64,
                            color: Colors.red.shade300,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'You are not logged in.',
                            style: TextStyle(
                              color: Colors.grey.shade700,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: _buildUsersQuery(currentUserId, premium).snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Padding(
                          padding: EdgeInsets.all(24),
                          child: Center(
                            child: CircularProgressIndicator(),
                          ),
                        );
                      }

                      if (snapshot.hasError) {
                        print(
                            '🔴 [USERS_LIST] Error loading users: ${snapshot.error}');
                        final errorText = snapshot.error.toString();
                        final bool indexError =
                            errorText.contains('FAILED_PRECONDITION') ||
                                errorText.contains('indexes');

                        return Padding(
                          padding: const EdgeInsets.all(24),
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.error_outline,
                                  size: 64,
                                  color: Colors.red.shade300,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  indexError
                                      ? 'Please contact support. Search indexing required.'
                                      : 'Failed to load users.',
                                  style: TextStyle(
                                    color: Colors.grey.shade700,
                                    fontSize: 16,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                if (!indexError) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    errorText,
                                    style: TextStyle(
                                      color: Colors.grey.shade500,
                                      fontSize: 12,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      }

                      final docs = snapshot.data?.docs ?? [];
                      print(
                          '🔵 [USERS_LIST] Loaded ${docs.length} potential matches');

                      if (docs.isEmpty) {
                        return Padding(
                          padding: const EdgeInsets.all(40),
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.people_outline,
                                  size: 80,
                                  color: Colors.grey.shade300,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'No matches yet',
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Invite more people to join Vivaha Bandhan.',
                                  style: TextStyle(
                                    color: Colors.grey.shade500,
                                    fontSize: 14,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      // Separate boosted and normal users
                      final List<QueryDocumentSnapshot<Map<String, dynamic>>>
                          boostedDocs = [];
                      final List<QueryDocumentSnapshot<Map<String, dynamic>>>
                          normalDocs = [];

                      final now = DateTime.now();

                      for (final doc in docs) {
                        final data = doc.data();
                        bool isBoosted = false;
                        try {
                          final active =
                              (data['boostActive'] as bool?) ?? false;
                          if (active) {
                            final boostUntilTs = data['boostUntil'];
                            if (boostUntilTs != null &&
                                boostUntilTs is Timestamp) {
                              final until = boostUntilTs.toDate();
                              if (until.isAfter(now)) {
                                isBoosted = true;
                              } else {
                                // Expired boost treated as false in UI
                                isBoosted = false;
                              }
                            } else {
                              // No valid boostUntil, treat as not boosted
                              isBoosted = false;
                            }
                          }
                        } catch (e) {
                          // Any parsing issue: treat as not boosted
                          isBoosted = false;
                        }

                        if (isBoosted) {
                          print(
                              '🔵 [BOOST] Rendering boosted profile: ${doc.id}');
                          boostedDocs.add(doc);
                        } else {
                          normalDocs.add(doc);
                        }
                      }

                      final orderedDocs = [...boostedDocs, ...normalDocs];

                      return ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: orderedDocs.length,
                        itemBuilder: (context, index) {
                          final doc = orderedDocs[index];
                          final data = doc.data();
                          final otherUserId = doc.id;
                          final fullName =
                              (data['fullName'] as String?) ?? 'Unknown User';
                          final city = (data['city'] as String?) ?? '';
                          final imageUrl =
                              (data['profileImageUrl'] as String?) ?? '';
                          final phoneNumber =
                              (data['phoneNumber'] as String?) ?? '';

                          bool isBoosted = false;
                          try {
                            final active =
                                (data['boostActive'] as bool?) ?? false;
                            if (active) {
                              final boostUntilTs = data['boostUntil'];
                              if (boostUntilTs != null &&
                                  boostUntilTs is Timestamp) {
                                final until = boostUntilTs.toDate();
                                if (until.isAfter(now)) {
                                  isBoosted = true;
                                }
                              }
                            }
                          } catch (_) {
                            isBoosted = false;
                          }

                          return _buildUserCard(
                            context: context,
                            messageController: messageController,
                            otherUserId: otherUserId,
                            fullName: fullName,
                            city: city,
                            imageUrl: imageUrl,
                            phoneNumber: phoneNumber,
                            isBoosted: isBoosted,
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Query<Map<String, dynamic>> _buildUsersQuery(
      String currentUserId, bool premium) {
    Query<Map<String, dynamic>> query = FirebaseFirestore.instance
        .collection('users')
        .where(FieldPath.documentId, isNotEqualTo: currentUserId);

    // Never apply filters for non-premium users
    if (!premium || !_filtersApplied) {
      return query;
    }

    // Apply advanced filters for premium users only
    if (_minAge != null) {
      query = query.where('age', isGreaterThanOrEqualTo: _minAge);
    }
    if (_maxAge != null) {
      query = query.where('age', isLessThanOrEqualTo: _maxAge);
    }
    if (_cityFilter.isNotEmpty) {
      query = query.where('city', isEqualTo: _cityFilter);
    }
    if (_genderFilter.isNotEmpty) {
      query = query.where('gender', isEqualTo: _genderFilter);
    }

    return query;
  }

  Widget _buildUserCard({
    required BuildContext context,
    required MessageController messageController,
    required String otherUserId,
    required String fullName,
    required String city,
    required String imageUrl,
    required String phoneNumber,
    required bool isBoosted,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Material(
        color: Colors.transparent,
        child: Stack(
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () async {
                try {
                  print(
                      '🔵 [USERS_LIST] Starting chat with user: $otherUserId ($fullName)');
                  await messageController.initializeChatRoom(otherUserId);
                  Get.toNamed(
                    '/chat',
                    arguments: {
                      'otherUserId': otherUserId,
                      'otherUserName': fullName,
                      'otherUserImage': imageUrl,
                    },
                  );
                } catch (e) {
                  print('🔴 [USERS_LIST] Error starting chat: $e');
                  Get.snackbar(
                    'Error',
                    'Failed to start chat: ${e.toString()}',
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: Colors.red,
                    colorText: Colors.white,
                  );
                }
              },
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: isBoosted
                      ? Border.all(
                          color: Colors.amber.shade400,
                          width: 1.8,
                        )
                      : null,
                  boxShadow: [
                    BoxShadow(
                      color: isBoosted
                          ? Colors.amber.withOpacity(0.5)
                          : Colors.black.withOpacity(0.05),
                      blurRadius: isBoosted ? 16 : 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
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
                      ),
                      child: imageUrl.isNotEmpty
                          ? ClipOval(
                              child: Image.network(
                                imageUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return const Icon(
                                    Icons.person,
                                    size: 28,
                                    color: Colors.white,
                                  );
                                },
                              ),
                            )
                          : const Icon(
                              Icons.person,
                              size: 28,
                              color: Colors.white,
                            ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            fullName,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            city.isNotEmpty ? city : 'City not specified',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: Icon(
                        Icons.phone_enabled_outlined,
                        color: AppTheme.pureGold,
                        size: 22,
                      ),
                      tooltip: 'View Phone',
                      onPressed: () async {
                        print('🔵 [PREMIUM] View Phone tapped');
                        final bool premium = isUserPremium();
                        print('🔵 [PREMIUM] User is premium: $premium');
                        try {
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
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(Icons.call, color: AppTheme.pureGold),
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
                              '🔴 [PREMIUM] Error showing phone number: $e\n$stackTrace');
                          Get.snackbar(
                            'Error',
                            'Failed to show phone number. Please try again.',
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor: Colors.red,
                            colorText: Colors.white,
                          );
                        }
                      },
                    ),
                    const Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: Colors.grey,
                    ),
                  ],
                ),
              ),
            ),
            if (isBoosted)
              Positioned(
                top: 8,
                right: 16,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.amber.shade400,
                        Colors.orange.shade700,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'BOOSTED',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}


