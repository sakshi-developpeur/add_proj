import 'package:flutter/material.dart';
import 'package:get/get.dart';


import 'homepage_logic.dart';
import 'homepage_state.dart';

class HomeWidget extends StatefulWidget {
  const HomeWidget({Key? key}) : super(key: key);

  @override
  State<HomeWidget> createState() => _HomeWidgetState();
}

class _HomeWidgetState extends State<HomeWidget> {
  final HomeLogic logic = Get.put(HomeLogic());
  final HomeState state = Get.find<HomeLogic>().state;

  // App colors
  static const Color primaryRed = Color(0xFFDC143C);
  static const Color primaryBlack = Color(0xFF000000);
  static const Color primaryWhite = Color(0xFFFFFFFF);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primaryWhite,
      appBar: _buildAppBar(),
      drawer: _buildDrawer(),
      body: Obx(() => _buildBody()),
      bottomNavigationBar: _buildBottomNavigation(),
      floatingActionButton: FloatingActionButton(
        onPressed: () => logic.refreshDashboard(),
        backgroundColor: primaryRed,
        child: const Icon(Icons.refresh, color: primaryWhite),
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: primaryWhite,
      elevation: 2,
      shadowColor: Colors.grey.withOpacity(0.3),
      title: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: primaryRed,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.play_circle_filled,
              color: primaryWhite,
              size: 24,
            ),
          ),
          const SizedBox(width: 10),
          const Text(
            'QuickTV',
            style: TextStyle(
              color: primaryBlack,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
      actions: [
        // Search button
        IconButton(
          icon: const Icon(Icons.search, color: primaryBlack),
          onPressed: () => _showSearchBottomSheet(),
        ),

        // Notifications
        Stack(
          children: [
            IconButton(
              icon: const Icon(Icons.notifications, color: primaryBlack),
              onPressed: () => _showNotifications(),
            ),
            Obx(() => state.notificationCount.value > 0
                ? Positioned(
              right: 8,
              top: 8,
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: primaryRed,
                  borderRadius: BorderRadius.circular(10),
                ),
                constraints: const BoxConstraints(
                  minWidth: 16,
                  minHeight: 16,
                ),
                child: Text(
                  '${state.notificationCount.value}',
                  style: const TextStyle(
                    color: primaryWhite,
                    fontSize: 10,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            )
                : const SizedBox()),
          ],
        ),
      ],
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: Column(
        children: [
          // Drawer header
          Obx(() => UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: primaryRed),
            accountName: Text(
              state.userName.value.isNotEmpty
                  ? state.userName.value
                  : 'User Name',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            accountEmail: Text(
              state.userCode.value.isNotEmpty
                  ? 'ID: ${state.userCode.value}'
                  : 'User ID not available',
            ),
            currentAccountPicture: CircleAvatar(
              backgroundColor: primaryWhite,
              child: Text(
                state.userName.value.isNotEmpty
                    ? state.userName.value[0].toUpperCase()
                    : 'U',
                style: const TextStyle(
                  color: primaryRed,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          )),

          // Drawer items
          ListTile(
            leading: const Icon(Icons.home, color: primaryRed),
            title: const Text('Home'),
            onTap: () {
              Get.back();
              logic.onBottomNavTap(0);
            },
          ),
          ListTile(
            leading: const Icon(Icons.video_library, color: primaryRed),
            title: const Text('Browse Videos'),
            onTap: () {
              Get.back();
              logic.onBottomNavTap(1);
            },
          ),
          ListTile(
            leading: const Icon(Icons.subscriptions, color: primaryRed),
            title: const Text('Subscriptions'),
            onTap: () {
              Get.back();
              logic.onBottomNavTap(2);
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings, color: primaryRed),
            title: const Text('Settings'),
            onTap: () {
              Get.back();
              Get.snackbar('Info', 'Settings feature coming soon!');
            },
          ),
          ListTile(
            leading: const Icon(Icons.help, color: primaryRed),
            title: const Text('Help & Support'),
            onTap: () {
              Get.back();
              Get.snackbar('Info', 'Help & Support feature coming soon!');
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Logout'),
            onTap: logic.logout,
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (state.isLoading.value) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(primaryRed),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: logic.refreshDashboard,
      color: primaryRed,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildWelcomeSection(),
            const SizedBox(height: 20),
            _buildDashboardGrid(),
            const SizedBox(height: 20),
            _buildQuickActions(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [primaryRed, primaryRed.withOpacity(0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Obx(() => Text(
            'Welcome back, ${state.profileName.value.isNotEmpty ? state.profileName.value : state.userName.value}!',
            style: const TextStyle(
              color: primaryWhite,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          )),
          const SizedBox(height: 8),
          const Text(
            'Ready to explore the world of entertainment?',
            style: TextStyle(
              color: primaryWhite,
              fontSize: 16,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => logic.onBottomNavTap(1),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryWhite,
              foregroundColor: primaryRed,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: const Text(
              'Start Exploring',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardGrid() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Dashboard Overview',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: primaryBlack,
          ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.5,
          ),
          itemCount: state.dashboardItems.length,
          itemBuilder: (context, index) {
            final item = state.dashboardItems[index];
            return _buildDashboardCard(item);
          },
        ),
      ],
    );
  }

  Widget _buildDashboardCard(DashboardItem item) {
    return GestureDetector(
      onTap: () => logic.onDashboardItemTap(item),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: primaryWhite,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.withOpacity(0.2)),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(
                  item.icon,
                  color: item.color,
                  size: 28,
                ),
                Text(
                  item.count,
                  style: TextStyle(
                    color: item.color,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              item.title,
              style: const TextStyle(
                color: primaryBlack,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick Actions',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: primaryBlack,
          ),
        ),
        const SizedBox(height: 12),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: state.quickActions.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final action = state.quickActions[index];
            return _buildQuickActionCard(action);
          },
        ),
      ],
    );
  }

  Widget _buildQuickActionCard(QuickAction action) {
    return GestureDetector(
      onTap: () => logic.onQuickActionTap(action),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: primaryWhite,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.withOpacity(0.2)),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: primaryRed.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                action.icon,
                color: primaryRed,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    action.title,
                    style: const TextStyle(
                      color: primaryBlack,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    action.subtitle,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              color: Colors.grey,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  Obx _buildBottomNavigation() {
    return Obx(() => BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      currentIndex: state.selectedIndex.value,
      onTap: logic.onBottomNavTap,
      selectedItemColor: primaryRed,
      unselectedItemColor: Colors.grey,
      backgroundColor: primaryWhite,
      elevation: 8,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.video_library),
          label: 'Browse',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.subscriptions),
          label: 'Subscriptions',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person),
          label: 'Profile',
        ),
      ],
    ));
  }

  void _showSearchBottomSheet() {
    Get.bottomSheet(
      Container(
        height: Get.height * 0.7,
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: primaryWhite,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // Search field
            TextField(
              controller: state.searchController,
              onChanged: logic.onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Search videos, channels...',
                prefixIcon: const Icon(Icons.search, color: primaryRed),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: logic.clearSearch,
                ),
              ),
              autofocus: true,
            ),
            const SizedBox(height: 16),

            // Search results
            Expanded(
              child: Obx(() => state.searchResults.isEmpty
                  ? const Center(
                child: Text(
                  'Start typing to search...',
                  style: TextStyle(color: Colors.grey),
                ),
              )
                  : ListView.builder(
                itemCount: state.searchResults.length,
                itemBuilder: (context, index) {
                  final result = state.searchResults[index];
                  return ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: primaryRed,
                      child: Icon(Icons.search, color: primaryWhite),
                    ),
                    title: Text(result.title),
                    subtitle: Text(result.subtitle),
                    onTap: () {
                      Get.back();
                      Get.snackbar('Info', 'Search result tapped');
                    },
                  );
                },
              )),
            ),
          ],
        ),
      ),
    );
  }

  void _showNotifications() {
    Get.bottomSheet(
      Container(
        height: Get.height * 0.6,
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: primaryWhite,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Notifications',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: primaryBlack,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Obx(() => ListView.separated(
                itemCount: state.notifications.length,
                separatorBuilder: (context, index) => const Divider(),
                itemBuilder: (context, index) {
                  final notification = state.notifications[index];
                  return ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: primaryRed,
                      child: Icon(Icons.notifications, color: primaryWhite),
                    ),
                    title: Text(notification.title),
                    subtitle: Text(notification.message),
                    trailing: Text(
                      '${notification.timestamp.hour}:${notification.timestamp.minute}',
                      style: const TextStyle(color: Colors.grey),
                    ),
                  );
                },
              )),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    Get.delete<HomeLogic>();
    super.dispose();
  }
}
