import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/settings_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../modules/auth/controllers/auth_controller.dart';

/// Settings view
class SettingsView extends GetView<SettingsController> {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Theme section
          _buildSectionHeader('Appearance'),
          _buildThemeSelector(),
          const SizedBox(height: 24),

          // Account section
          _buildSectionHeader('Account'),
          _buildAccountTile(),
          const SizedBox(height: 24),

          // App info section
          _buildSectionHeader('About'),
          _buildAboutTile(),
          const SizedBox(height: 24),

          // Logout
          _buildLogoutButton(),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }

  Widget _buildThemeSelector() {
    return Card(
      child: Obx(
        () => Column(
          children: [
            RadioListTile<String>(
              title: const Text('System'),
              subtitle: const Text('Follow system theme'),
              value: 'system',
              groupValue: controller.themeMode.value,
              onChanged: (value) => controller.setThemeMode(value!),
            ),
            RadioListTile<String>(
              title: const Text('Light'),
              value: 'light',
              groupValue: controller.themeMode.value,
              onChanged: (value) => controller.setThemeMode(value!),
            ),
            RadioListTile<String>(
              title: const Text('Dark'),
              value: 'dark',
              groupValue: controller.themeMode.value,
              onChanged: (value) => controller.setThemeMode(value!),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountTile() {
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.person_outline_rounded),
            title: const Text('Profile'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () {
              // TODO: Navigate to profile
            },
          ),
          ListTile(
            leading: const Icon(Icons.lock_outline_rounded),
            title: const Text('Change Password'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () {
              // TODO: Navigate to change password
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAboutTile() {
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.info_outline_rounded),
            title: const Text('App Version'),
            trailing: const Text('1.0.0'),
          ),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: const Text('Terms of Service'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () {
              // TODO: Open terms
            },
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: const Text('Privacy Policy'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () {
              // TODO: Open privacy policy
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLogoutButton() {
    return ElevatedButton.icon(
      onPressed: () {
        Get.defaultDialog(
          title: 'Logout',
          middleText: 'Are you sure you want to logout?',
          textConfirm: 'Logout',
          textCancel: 'Cancel',
          confirmTextColor: Colors.white,
          buttonColor: AppColors.error,
          onConfirm: () {
            Get.back();
            Get.find<AuthController>().logout();
          },
        );
      },
      icon: const Icon(Icons.logout_rounded),
      label: const Text('Logout'),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.error,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(48),
      ),
    );
  }
}
