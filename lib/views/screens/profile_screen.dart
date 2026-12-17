import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:location_visit_tracker/controllers/profile_controller.dart';
import 'package:location_visit_tracker/widgets/custom_card.dart';
import 'package:location_visit_tracker/widgets/custom_button.dart';
import 'package:location_visit_tracker/widgets/custom_textfield.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final profileController = Get.find<ProfileController>();
  late TextEditingController nameController;
  late TextEditingController emailController;
  late TextEditingController phoneController;
  late TextEditingController designationController;
  late TextEditingController departmentController;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  void _initializeControllers() {
    nameController = TextEditingController(
      text: profileController.getUserName(),
    );
    emailController = TextEditingController(
      text: profileController.getUserEmail(),
    );
    phoneController = TextEditingController(
      text: profileController.getUserPhone(),
    );
    designationController = TextEditingController(
      text: profileController.getUserDesignation(),
    );
    departmentController = TextEditingController(
      text: profileController.getUserDepartment(),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    designationController.dispose();
    departmentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.blue.shade900,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile Header
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: Colors.blue.shade100,
                        borderRadius: BorderRadius.circular(50),
                      ),
                      child: Icon(
                        Icons.person,
                        size: 60,
                        color: Colors.blue.shade900,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Obx(
                      () => Text(
                        profileController.getUserName(),
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Obx(
                      () => Text(
                        profileController.getUserDesignation(),
                        style: Theme.of(
                          context,
                        ).textTheme.bodyMedium?.copyWith(color: Colors.grey),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // User ID
              CustomCard(
                margin: const EdgeInsets.only(bottom: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Employee ID',
                          style: Theme.of(
                            context,
                          ).textTheme.bodySmall?.copyWith(color: Colors.grey),
                        ),
                        const SizedBox(height: 4),
                        Obx(
                          () => Text(
                            profileController.getUserId(),
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                    Icon(Icons.badge, color: Colors.blue.shade600),
                  ],
                ),
              ),

              // Department
              CustomCard(
                margin: const EdgeInsets.only(bottom: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Department',
                          style: Theme.of(
                            context,
                          ).textTheme.bodySmall?.copyWith(color: Colors.grey),
                        ),
                        const SizedBox(height: 4),
                        Obx(
                          () => Text(
                            profileController.getUserDepartment(),
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                    Icon(Icons.business, color: Colors.blue.shade600),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Edit Profile Section
              Obx(
                () => profileController.isEditMode.value
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Edit Profile',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 16),
                          CustomTextField(
                            label: 'Full Name',
                            controller: nameController,
                            prefixIcon: Icons.person,
                          ),
                          const SizedBox(height: 16),
                          CustomTextField(
                            label: 'Email',
                            controller: emailController,
                            keyboardType: TextInputType.emailAddress,
                            prefixIcon: Icons.email_outlined,
                          ),
                          const SizedBox(height: 16),
                          CustomTextField(
                            label: 'Phone',
                            controller: phoneController,
                            keyboardType: TextInputType.phone,
                            prefixIcon: Icons.phone_outlined,
                          ),
                          const SizedBox(height: 16),
                          CustomTextField(
                            label: 'Designation',
                            controller: designationController,
                            prefixIcon: Icons.work_outline,
                          ),
                          const SizedBox(height: 16),
                          CustomTextField(
                            label: 'Department',
                            controller: departmentController,
                            prefixIcon: Icons.business_outlined,
                          ),
                          const SizedBox(height: 24),
                          Row(
                            children: [
                              Expanded(
                                child: CustomButton(
                                  label: 'Save Changes',
                                  onPressed: () => _saveProfile(),
                                  backgroundColor: Colors.green,
                                  icon: Icons.check,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: CustomButton(
                                  label: 'Cancel',
                                  onPressed: () {
                                    profileController.toggleEditMode();
                                    _initializeControllers();
                                  },
                                  backgroundColor: Colors.grey,
                                  icon: Icons.close,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                        ],
                      )
                    : CustomButton(
                        label: 'Edit Profile',
                        onPressed: profileController.toggleEditMode,
                        icon: Icons.edit,
                        backgroundColor: Colors.blue.shade600,
                      ),
              ),

              const SizedBox(height: 24),

              // Account Section
              Text(
                'Account',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 16),

              // Contact Support
              CustomCard(
                margin: const EdgeInsets.only(bottom: 12),
                onTap: () => _showContactSupport(),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.help_outline, color: Colors.blue.shade600),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Contact Support',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            Text(
                              'Get help with your account',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: Colors.grey),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: Colors.grey.shade400,
                    ),
                  ],
                ),
              ),

              // About App
              CustomCard(
                margin: const EdgeInsets.only(bottom: 12),
                onTap: () => _showAbout(),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.blue.shade600),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'About App',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            Text(
                              'Version 1.0.0',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: Colors.grey),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: Colors.grey.shade400,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Logout Button
              CustomButton(
                label: 'Logout',
                onPressed: () => _showLogoutConfirmation(),
                backgroundColor: Colors.red,
                icon: Icons.logout,
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  void _saveProfile() {
    // Update the profile in the controller
    final updatedUser = profileController.userProfile.value?.copyWith(
      name: nameController.text,
      email: emailController.text,
      phone: phoneController.text,
      designation: designationController.text,
      department: departmentController.text,
    );

    if (updatedUser != null) {
      profileController.updateProfile(updatedUser);
    }
  }

  void _showContactSupport() {
    Get.snackbar(
      'Support',
      'Contact: support@locationvisittracker.com',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 3),
    );
  }

  void _showAbout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('About Location Visit Tracker'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Version: 1.0.0'),
            SizedBox(height: 12),
            Text(
              'Track your daily location visits,\nattendance, and work summary.',
            ),
            SizedBox(height: 12),
            Text('© 2024 All Rights Reserved'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showLogoutConfirmation() {
    Get.dialog(
      AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Get.back();
              profileController.logout();
            },
            child: const Text('Logout', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
