import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../utils/app_theme.dart';

class TermsAndConditionsScreen extends StatefulWidget {
  const TermsAndConditionsScreen({super.key});

  @override
  State<TermsAndConditionsScreen> createState() => _TermsAndConditionsScreenState();
}

class _TermsAndConditionsScreenState extends State<TermsAndConditionsScreen> {
  bool _isAgreed = false;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  Widget build(BuildContext context) {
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
                        'Terms & Conditions',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(width: 48), // Balance back button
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
                      // Header
                      IgnorePointer(
                        ignoring: true,
                        child: Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            gradient: AppTheme.globalHeaderGradient,
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(20),
                              topRight: Radius.circular(20),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.description,
                                color: Colors.white,
                                size: 32,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Terms & Conditions',
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Scrollable Terms Content
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildSection(
                                '1. Acceptance of Terms',
                                'By accessing and using Vivaha Bandhan, you accept and agree to be bound by the terms and provision of this agreement.',
                              ),
                              const SizedBox(height: 20),
                              _buildSection(
                                '2. User Accounts',
                                'You are responsible for maintaining the confidentiality of your account and password. You agree to accept responsibility for all activities that occur under your account.',
                              ),
                              const SizedBox(height: 20),
                              _buildSection(
                                '3. Privacy Policy',
                                'Your use of this app is also governed by our Privacy Policy. Please review our Privacy Policy to understand our practices regarding the collection and use of your personal information.',
                              ),
                              const SizedBox(height: 20),
                              _buildSection(
                                '4. User Conduct',
                                'You agree not to use the app to:\n• Post false, misleading, or fraudulent information\n• Harass, abuse, or harm other users\n• Violate any applicable laws or regulations\n• Transmit any viruses or malicious code',
                              ),
                              const SizedBox(height: 20),
                              _buildSection(
                                '5. Premium Membership',
                                'Premium features are available through subscription. Subscription terms, pricing, and cancellation policies are subject to change. Refunds are handled according to our refund policy.',
                              ),
                              const SizedBox(height: 20),
                              _buildSection(
                                '6. Content Ownership',
                                'You retain ownership of content you post. By posting content, you grant us a license to use, display, and distribute your content within the app.',
                              ),
                              const SizedBox(height: 20),
                              _buildSection(
                                '7. Limitation of Liability',
                                'Vivaha Bandhan shall not be liable for any indirect, incidental, special, consequential, or punitive damages resulting from your use of the app.',
                              ),
                              const SizedBox(height: 20),
                              _buildSection(
                                '8. Termination',
                                'We reserve the right to terminate or suspend your account at any time for violations of these terms or for any other reason we deem necessary.',
                              ),
                              const SizedBox(height: 20),
                              _buildSection(
                                '9. Changes to Terms',
                                'We reserve the right to modify these terms at any time. Your continued use of the app after changes constitutes acceptance of the new terms.',
                              ),
                              const SizedBox(height: 20),
                              _buildSection(
                                '10. Contact Information',
                                'For questions about these Terms & Conditions, please contact us at support@vivahabandhan.com',
                              ),
                              const SizedBox(height: 32),
                            ],
                          ),
                        ),
                      ),

                      // Agreement Checkbox
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          border: Border(
                            top: BorderSide(color: Colors.grey.shade200),
                          ),
                        ),
                        child: Row(
                          children: [
                            Checkbox(
                              value: _isAgreed,
                              onChanged: (value) {
                                setState(() {
                                  _isAgreed = value ?? false;
                                });
                              },
                              activeColor: AppTheme.primaryColor,
                            ),
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _isAgreed = !_isAgreed;
                                  });
                                },
                                child: Text(
                                  'I agree to the Terms & Conditions',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey.shade800,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Continue Button
                      Container(
                        padding: const EdgeInsets.all(20),
                        child: Container(
                          height: 56,
                          decoration: BoxDecoration(
                            gradient: _isAgreed
                                ? AppTheme.goldGradient
                                : null,
                            color: !_isAgreed
                                ? Colors.grey.shade300
                                : null,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: _isAgreed
                                ? AppTheme.goldShadow
                                : null,
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: _isAgreed ? _handleContinue : null,
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                alignment: Alignment.center,
                                child: const Text(
                                  'Continue',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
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

  Widget _buildSection(String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
                                color: AppTheme.primaryColor,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          content,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey.shade700,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Future<void> _handleContinue() async {
    try {
      final user = _auth.currentUser;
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

      // Save terms acceptance to Firestore
      await _firestore.collection('users').doc(user.uid).update({
        'termsAccepted': true,
        'termsAcceptedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      print('🔵 [TERMS] Terms accepted by user: ${user.uid}');

      // Navigate to PhotoUploadScreen (NEW FLOW: Biodata → Terms → Photo Upload)
      Get.offNamed('/photo-upload');
    } catch (e) {
      print('🔴 [TERMS] Error saving terms acceptance: $e');
      Get.snackbar(
        'Error',
        'Failed to save acceptance. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }
}

