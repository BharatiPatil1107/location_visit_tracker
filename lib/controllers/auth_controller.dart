import 'package:get/get.dart';
import 'package:location_visit_tracker/models/user_model.dart';
import 'package:location_visit_tracker/services/auth_service.dart';
import 'package:location_visit_tracker/services/storage_service.dart';

class AuthController extends GetxController {
  final authService = AuthService();
  final storageService = StorageService();

  final Rx<UserModel?> currentUser = Rx<UserModel?>(null);
  final RxBool isLoading = RxBool(false);
  final RxString errorMessage = RxString('');
  final RxBool isLoggedIn = RxBool(false);

  @override
  void onInit() {
    super.onInit();
    _checkLoginStatus();
  }

  void _checkLoginStatus() {
    isLoggedIn.value = storageService.isLoggedIn();
    if (isLoggedIn.value) {
      final userData = storageService.getUser();
      if (userData != null) {
        currentUser.value = UserModel.fromJson(userData);
      }
    }
  }

  Future<bool> login(String email, String password) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      // Validate input
      if (email.isEmpty || password.isEmpty) {
        errorMessage.value = 'Email and password are required';
        return false;
      }

      if (!authService.isValidEmail(email)) {
        errorMessage.value = 'Invalid email format';
        return false;
      }

      // Simulate API delay
      await Future.delayed(const Duration(milliseconds: 800));

      // Authenticate user
      final user = authService.login(email, password);

      if (user != null) {
        currentUser.value = user;
        isLoggedIn.value = true;

        // Save to storage
        await storageService.setLoggedIn(true);
        await storageService.saveUser(user.toJson());
        await storageService.setAuthToken('demo_token_${user.id}');

        return true;
      } else {
        errorMessage.value = 'Invalid email or password';
        return false;
      }
    } on Exception catch (e) {
      errorMessage.value = 'Login failed: ${e.toString()}';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    try {
      isLoading.value = true;
      currentUser.value = null;
      isLoggedIn.value = false;

      // Clear storage
      await storageService.clearUser();
      await storageService.setLoggedIn(false);
      await storageService.clearAuthToken();

      // Navigate to login
      Get.offAllNamed('/login');
    } catch (e) {
      errorMessage.value = 'Logout failed: ${e.toString()}';
    } finally {
      isLoading.value = false;
    }
  }

  List<Map<String, String>> getDemoAccounts() {
    return authService.getDemoAccounts();
  }

  /// Convenience getter to determine if the logged-in user is an administrator.
  bool get isAdmin {
    final user = currentUser.value;
    return user != null && user.designation.toLowerCase().contains('admin');
  }

  void clearErrorMessage() {
    errorMessage.value = '';
  }
}
