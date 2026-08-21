import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomeState {
  // User information
  RxString userName = ''.obs;
  RxString userCode = ''.obs;
  RxString profileName = ''.obs;
  RxString token = ''.obs;

  // App state
  RxBool isLoading = false.obs;
  RxBool isLoggedIn = false.obs;
  RxString errorMessage = ''.obs;

  // Bottom navigation
  RxInt selectedIndex = 0.obs;

  // Dashboard data
  RxList<DashboardItem> dashboardItems = <DashboardItem>[].obs;
  RxList<QuickAction> quickActions = <QuickAction>[].obs;

  // App drawer state
  RxBool isDrawerOpen = false.obs;

  // Search functionality
  final TextEditingController searchController = TextEditingController();
  RxString searchQuery = ''.obs;
  RxList<SearchResult> searchResults = <SearchResult>[].obs;

  // Notifications
  RxInt notificationCount = 0.obs;
  RxList<NotificationItem> notifications = <NotificationItem>[].obs;

  HomeState() {
    ///Initialize variables
    _initializeDashboardData();
    _initializeQuickActions();
  }

  void _initializeDashboardData() {
    dashboardItems.addAll([
      DashboardItem(
        title: 'Videos',
        count: '1,234',
        icon: Icons.play_circle_filled,
        color: const Color(0xFFDC143C),
      ),
      DashboardItem(
        title: 'Channels',
        count: '567',
        icon: Icons.tv,
        color: const Color(0xFF4CAF50),
      ),
      DashboardItem(
        title: 'Subscriptions',
        count: '89',
        icon: Icons.subscriptions,
        color: const Color(0xFF2196F3),
      ),
      DashboardItem(
        title: 'Watch Time',
        count: '45h',
        icon: Icons.access_time,
        color: const Color(0xFFF57C00),
      ),
    ]);
  }

  void _initializeQuickActions() {
    quickActions.addAll([
      QuickAction(
        title: 'Browse Videos',
        subtitle: 'Discover new content',
        icon: Icons.video_library,
        onTap: () => Get.snackbar('Info', 'Browse Videos feature coming soon!'),
      ),
      QuickAction(
        title: 'My Subscriptions',
        subtitle: 'View your subscribed channels',
        icon: Icons.subscriptions,
        onTap: () => Get.snackbar('Info', 'Subscriptions feature coming soon!'),
      ),
      QuickAction(
        title: 'Watch Later',
        subtitle: 'Continue watching your saved videos',
        icon: Icons.watch_later,
        onTap: () => Get.snackbar('Info', 'Watch Later feature coming soon!'),
      ),
      QuickAction(
        title: 'Settings',
        subtitle: 'Manage your account settings',
        icon: Icons.settings,
        onTap: () => Get.snackbar('Info', 'Settings feature coming soon!'),
      ),
    ]);
  }

  void dispose() {
    searchController.dispose();
  }
}

// Data models
class DashboardItem {
  final String title;
  final String count;
  final IconData icon;
  final Color color;

  DashboardItem({
    required this.title,
    required this.count,
    required this.icon,
    required this.color,
  });
}

class QuickAction {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  QuickAction({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });
}

class SearchResult {
  final String title;
  final String subtitle;
  final String imageUrl;

  SearchResult({
    required this.title,
    required this.subtitle,
    required this.imageUrl,
  });
}

class NotificationItem {
  final String title;
  final String message;
  final DateTime timestamp;
  final bool isRead;

  NotificationItem({
    required this.title,
    required this.message,
    required this.timestamp,
    this.isRead = false,
  });
}
