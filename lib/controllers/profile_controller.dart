import 'package:get/get.dart';
import 'package:location_visit_tracker/models/user_model.dart';
import 'package:location_visit_tracker/controllers/auth_controller.dart';

class ProfileController extends GetxController {
  final authController = Get.find<AuthController>();

  final Rx<UserModel?> userProfile = Rx<UserModel?>(null);
  final RxBool isLoading = RxBool(false);
  final RxBool isEditMode = RxBool(false);

  @override
  void onInit() {
    super.onInit();
    loadProfile();
  }

  void loadProfile() {
    userProfile.value = authController.currentUser.value;
  }

  String getUserName() {
    return userProfile.value?.name ?? 'User';
  }

  String getUserEmail() {
    return userProfile.value?.email ?? 'N/A';
  }

  String getUserPhone() {
    return userProfile.value?.phone ?? 'N/A';
  }

  String getUserDesignation() {
    return userProfile.value?.designation ?? 'N/A';
  }

  String getUserDepartment() {
    return userProfile.value?.department ?? 'N/A';
  }

  String getUserId() {
    return userProfile.value?.id ?? 'N/A';
  }

  void toggleEditMode() {
    isEditMode.value = !isEditMode.value;
  }

  Future<void> updateProfile(UserModel updatedUser) async {
    try {
      isLoading.value = true;
      // Simulate API call
      await Future.delayed(const Duration(milliseconds: 500));

      userProfile.value = updatedUser;
      authController.currentUser.value = updatedUser;

      // Save to storage
      await authController.storageService.saveUser(updatedUser.toJson());

      Get.snackbar(
        'Success',
        'Profile updated successfully',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update profile: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
      isEditMode.value = false;
    }
  }

  Future<void> logout() async {
    await authController.logout();
  }
}
