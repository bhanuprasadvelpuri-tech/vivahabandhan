import 'package:get/get.dart';
import '../controllers/profile_controller.dart';

bool isUserPremium() {
  try {
    final controller = Get.find<ProfileController>();
    return controller.isPremium.value == true;
  } catch (_) {
    // Fallback to non-premium if controller not available
    return false;
  }
}


