import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';


import 'homepage_state.dart';

class HomeLogic extends GetxController {
  final HomeState state = HomeState();

  @override
  void onInit() {
    super.onInit();
    _loadUserData();
    _loadNotifications();
  }

  @override
  void onClose() {
    state.dispose();
    super.onClose();
  }

  // Load user data from arguments or SharedPreferences
  void _loadUserData() async {
    try {
      // Get data from navigation arguments
      final arguments = Get.arguments as Map<String, dynamic>?;

      if (arguments != null) {
        state.userName.value = arguments['name'] ?? '';
        state.userCode.value = arguments['userCode'] ?? '';
        state.profileName.value = arguments['profileName'] ?? '';
        state.token.value = arguments['token'] ?? '';

        // Save to SharedPreferences for persistence
        await _saveUserData(arguments);
      } else {
        // Load from SharedPreferences
        await _loadUserFromStorage();
      }

      if (state.token.value.isNotEmpty) {
        state.isLoggedIn.value = true;
      }
    } catch (e) {
      state.errorMessage.value = 'Failed to load user data';
      print('Error loading user data: $e');
    }
  }

  // Save user data to SharedPreferences
  Future<void> _saveUserData(Map<String, dynamic> userData) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_data', jsonEncode(userData));
      await prefs.setBool('is_logged_in', true);
    } catch (e) {
      print('Error saving user data: $e');
    }
  }

  // Load user data from SharedPreferences
  Future<void> _loadUserFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userDataJson = prefs.getString('user_data');
      final isLoggedIn = prefs.getBool('is_logged_in') ?? false;

      if (userDataJson != null && isLoggedIn) {
        final userData = jsonDecode(userDataJson) as Map<String, dynamic>;
        state.userName.value = userData['name'] ?? '';
        state.userCode.value = userData['userCode'] ?? '';
        state.profileName.value = userData['profileName'] ?? '';
        state.token.value = userData['token'] ?? '';
        state.isLoggedIn.value = true;
      }
    } catch (e) {
      print('Error loading user from storage: $e');
    }
  }

  // Load notifications (mock data)
  void _loadNotifications() {
    state.notifications.addAll([
      NotificationItem(
        title: 'Welcome to QuickTV!',
        message: 'Thanks for joining our community',
        timestamp: DateTime.now().subtract(const Duration(minutes: 10)),
      ),
      NotificationItem(
        title: 'New Features Available',
        message: 'Check out the latest updates in your dashboard',
        timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      ),
    ]);
    state.notificationCount.value = state.notifications.length;
  }

  // Bottom navigation
  void onBottomNavTap(int index) {
    state.selectedIndex.value = index;

    switch (index) {
      case 0:
      // Home - already here
        break;
      case 1:
      // Browse
        Get.snackbar(
          'Info',
          'Browse feature coming soon!',
          backgroundColor: const Color(0xFFDC143C),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
        break;
      case 2:
      // Subscriptions
        Get.snackbar(
          'Info',
          'Subscriptions feature coming soon!',
          backgroundColor: const Color(0xFFDC143C),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
        break;
      case 3:
      // Profile
        _showProfile();
        break;
    }
  }

  // Show user profile
  void _showProfile() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Profile header
            Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: const Color(0xFFDC143C),
                  child: Text(
                    state.userName.value.isNotEmpty
                        ? state.userName.value[0].toUpperCase()
                        : 'U',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        state.userName.value.isNotEmpty
                            ? state.userName.value
                            : 'User Name',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      Text(
                        state.userCode.value.isNotEmpty
                            ? 'ID: ${state.userCode.value}'
                            : 'User ID not available',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Profile options
            ListTile(
              leading: const Icon(Icons.settings, color: Color(0xFFDC143C)),
              title: const Text('Settings'),
              onTap: () {
                Get.back();
                Get.snackbar('Info', 'Settings feature coming soon!');
              },
            ),
            ListTile(
              leading: const Icon(Icons.help, color: Color(0xFFDC143C)),
              title: const Text('Help & Support'),
              onTap: () {
                Get.back();
                Get.snackbar('Info', 'Help & Support feature coming soon!');
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Logout'),
              onTap: logout,
            ),
          ],
        ),
      ),
    );
  }

  // Search functionality
  void onSearchChanged(String query) {
    state.searchQuery.value = query;

    if (query.isEmpty) {
      state.searchResults.clear();
      return;
    }

    // Mock search results
    state.searchResults.clear();
    state.searchResults.addAll([
      SearchResult(
        title: 'Search result for "$query"',
        subtitle: 'Mock search result',
        imageUrl: '',
      ),
    ]);
  }

  // Clear search
  void clearSearch() {
    state.searchController.clear();
    state.searchQuery.value = '';
    state.searchResults.clear();
  }

  // Refresh dashboard
  Future<void> refreshDashboard() async {
    state.isLoading.value = true;

    // Simulate API call
    await Future.delayed(const Duration(seconds: 2));

    // Update dashboard data
    _loadNotifications();

    state.isLoading.value = false;

    Get.snackbar(
      'Success',
      'Dashboard refreshed successfully',
      backgroundColor: Colors.green,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  // Logout functionality
  void logout() async {
    try {
      Get.back(); // Close profile bottom sheet

      // Show confirmation dialog
      final result = await Get.dialog<bool>(
        AlertDialog(
          title: const Text('Logout'),
          content: const Text('Are you sure you want to logout?'),
          actions: [
            TextButton(
              onPressed: () => Get.back(result: false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Get.back(result: true),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDC143C),
              ),
              child: const Text('Logout'),
            ),
          ],
        ),
      );

      if (result == true) {
        // Clear user data from SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('user_data');
        await prefs.setBool('is_logged_in', false);

        // Reset state
        state.userName.value = '';
        state.userCode.value = '';
        state.profileName.value = '';
        state.token.value = '';
        state.isLoggedIn.value = false;

        // Navigate to login
        Get.offAllNamed('/login');

        Get.snackbar(
          'Success',
          'Logged out successfully',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to logout. Please try again.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  // Handle dashboard item tap
  void onDashboardItemTap(DashboardItem item) {
    Get.snackbar(
      'Info',
      '${item.title} feature coming soon!',
      backgroundColor: item.color,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  // Handle quick action tap
  void onQuickActionTap(QuickAction action) {
    action.onTap();
  }

  // Toggle drawer
  void toggleDrawer() {
    state.isDrawerOpen.value = !state.isDrawerOpen.value;
  }
}
