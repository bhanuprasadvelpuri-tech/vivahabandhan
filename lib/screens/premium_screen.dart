import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/profile_controller.dart';
import '../utils/app_theme.dart';

class PremiumScreen extends StatelessWidget {
  const PremiumScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileController profileController =
        Get.isRegistered<ProfileController>()
            ? Get.find<ProfileController>()
            : Get.put(ProfileController());

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          color: AppTheme.primaryColor,
        ),
        child: Column(
          children: [
            // Header
            Container(
              decoration: BoxDecoration(
                color: AppTheme.primaryColor,
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryColor.withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.arrow_back, color: AppTheme.textOnMaroon),
                        onPressed: () => Get.back(),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Premium Membership',
                        style: TextStyle(
                          color: AppTheme.textOnMaroon,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Obx(
                  () {
                    final isPremium = profileController.isPremium.value;
                    final expiry = profileController.premiumExpiry.value;
                    String statusText;

                    if (isPremium && expiry != null) {
                      statusText =
                          'Premium active till: ${expiry.day}-${expiry.month}-${expiry.year}';
                    } else {
                      statusText = 'Upgrade to unlock premium features';
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Large Crown Icon (3D styled)
                        Center(
                          child: Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: AppTheme.pureGold.withOpacity(0.2),
                              shape: BoxShape.circle,
                              boxShadow: AppTheme.premiumShadow,
                            ),
                            child: const Icon(
                              Icons.workspace_premium,
                              size: 80,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Premium Status Card
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: AppTheme.cardShadow,
                          ),
                          child: Column(
                            children: [
                              const Text(
                                'Vivaha Bandhan Premium',
                                style: TextStyle(
                                  color: AppTheme.textOnMaroon,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                statusText,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),

                        // Premium Benefits List
                        Text(
                          'Premium Benefits',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textOnMaroon,
                              ),
                        ),
                        const SizedBox(height: 16),
                        _buildBenefitItem(
                          icon: Icons.chat_bubble_outline,
                          title: 'Unlimited Chat',
                          subtitle: 'Send unlimited messages to your matches without restrictions.',
                        ),
                        _buildBenefitItem(
                          icon: Icons.call_outlined,
                          title: 'View Phone Number',
                          subtitle: 'See contact details of your preferred matches instantly.',
                        ),
                        _buildBenefitItem(
                          icon: Icons.visibility_outlined,
                          title: 'Who Viewed You',
                          subtitle: 'Know who is interested in your profile.',
                        ),
                        _buildBenefitItem(
                          icon: Icons.trending_up,
                          title: 'Profile Boost',
                          subtitle: 'Boost your profile to appear at the top of search results.',
                        ),
                        _buildBenefitItem(
                          icon: Icons.flash_on,
                          title: 'Instant Match Priority',
                          subtitle: 'Get priority in match suggestions and notifications.',
                        ),

                        const SizedBox(height: 32),
                        Text(
                          'Choose Your Plan',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textOnMaroon,
                              ),
                        ),
                        const SizedBox(height: 16),

                        // Pricing Cards
                        _buildPricingCard(
                          context: context,
                          title: '1 Month',
                          price: '₹499',
                          originalPrice: '₹999',
                          discount: '50% OFF',
                          subtitle: 'Perfect to try Premium',
                          features: [
                            'All Premium Features',
                            '1 Month Access',
                            'Cancel Anytime',
                          ],
                          isPopular: false,
                          onTap: () => profileController.upgradeToPremium(30),
                        ),
                        const SizedBox(height: 16),
                        _buildPricingCard(
                          context: context,
                          title: '3 Months',
                          price: '₹1,299',
                          originalPrice: '₹2,997',
                          discount: '57% OFF',
                          subtitle: 'Best value for serious seekers',
                          features: [
                            'All Premium Features',
                            '3 Months Access',
                            'Save ₹1,698',
                            'Most Popular',
                          ],
                          isPopular: true,
                          onTap: () => profileController.upgradeToPremium(90),
                        ),
                        const SizedBox(height: 16),
                        _buildPricingCard(
                          context: context,
                          title: '1 Year',
                          price: '₹3,999',
                          originalPrice: '₹11,988',
                          discount: '67% OFF',
                          subtitle: 'For long-term serious commitment',
                          features: [
                            'All Premium Features',
                            '1 Year Access',
                            'Save ₹7,989',
                            'Best Value',
                          ],
                          isPopular: false,
                          onTap: () => profileController.upgradeToPremium(365),
                        ),
                        const SizedBox(height: 32),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBenefitItem({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.pureGold.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.pureGold.withOpacity(0.3),
          width: 1.5,
        ),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.pureGold.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: AppTheme.pureGold,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.check_circle,
                      size: 18,
                      color: AppTheme.pureGold,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPricingCard({
    required BuildContext context,
    required String title,
    required String price,
    required String originalPrice,
    required String discount,
    required String subtitle,
    required List<String> features,
    required bool isPopular,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppTheme.pureGold.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isPopular ? AppTheme.pureGold : AppTheme.pureGold.withOpacity(0.5),
            width: isPopular ? 2.5 : 1.5,
          ),
          boxShadow: isPopular ? AppTheme.premiumShadow : AppTheme.cardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Popular Badge
            if (isPopular)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'MOST POPULAR',
                  style: TextStyle(
                              color: AppTheme.textPrimary,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            if (isPopular) const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      price,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.pureGold,
                      ),
                    ),
                    Text(
                      originalPrice,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary.withOpacity(0.7),
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.only(top: 4),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppTheme.pureGold.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        discount,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
            Divider(color: AppTheme.textSecondary),
            const SizedBox(height: 16),
            ...features.map((feature) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Icon(
                        Icons.check_circle,
                        size: 18,
                        color: AppTheme.pureGold,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          feature,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                )),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor,
                borderRadius: BorderRadius.circular(12),
                boxShadow: AppTheme.cardShadow,
              ),
              child: const Text(
                'Subscribe Now',
                textAlign: TextAlign.center,
                style: TextStyle(
                              color: AppTheme.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
