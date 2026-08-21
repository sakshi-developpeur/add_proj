import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'nopagefound_logic.dart';
import 'nopagefound_state.dart';


class NotFoundWidget extends StatefulWidget {
  const NotFoundWidget({Key? key}) : super(key: key);

  @override
  State<NotFoundWidget> createState() => _NotFoundWidgetState();
}

class _NotFoundWidgetState extends State<NotFoundWidget> {
  final NotFoundLogic logic = Get.put(NotFoundLogic());
  final NotFoundState state = Get.find<NotFoundLogic>().state;

  // App colors
  static const Color primaryRed = Color(0xFFDC143C);
  static const Color primaryBlack = Color(0xFF000000);
  static const Color primaryWhite = Color(0xFFFFFFFF);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primaryWhite,
      appBar: AppBar(
        backgroundColor: primaryWhite,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: primaryBlack),
          onPressed: logic.goBack,
        ),
        title: const Text(
          'Page Not Found',
          style: TextStyle(
            color: primaryBlack,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: primaryBlack),
            onPressed: logic.refreshPage,
          ),
          IconButton(
            icon: const Icon(Icons.share, color: primaryBlack),
            onPressed: logic.shareError,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 40),
            _buildErrorAnimation(),
            const SizedBox(height: 40),
            _buildErrorContent(),
            const SizedBox(height: 40),
            _buildNavigationSuggestions(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorAnimation() {
    return AnimatedBuilder(
      animation: logic.bounceAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: logic.bounceAnimation.value,
          child: Column(
            children: [
              // Error icon with animation
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: primaryRed.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(60),
                  border: Border.all(
                    color: primaryRed.withOpacity(0.3),
                    width: 2,
                  ),
                ),
                child: const Icon(
                  Icons.error_outline,
                  size: 60,
                  color: primaryRed,
                ),
              ),
              const SizedBox(height: 20),

              // 404 Text with gradient
              Obx(() => ShaderMask(
                shaderCallback: (bounds) => LinearGradient(
                  colors: [primaryRed, primaryRed.withOpacity(0.7)],
                ).createShader(bounds),
                child: Text(
                  state.errorTitle.value,
                  style: const TextStyle(
                    fontSize: 72,
                    fontWeight: FontWeight.bold,
                    color: primaryWhite,
                  ),
                ),
              )),
            ],
          ),
        );
      },
    );
  }

  Widget _buildErrorContent() {
    return Column(
      children: [
        // Error title
        Obx(() => Text(
          state.errorSubtitle.value,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: primaryBlack,
          ),
          textAlign: TextAlign.center,
        )),
        const SizedBox(height: 12),

        // Error description
        Obx(() => Text(
          state.errorDescription.value,
          style: const TextStyle(
            fontSize: 16,
            color: Colors.grey,
            height: 1.5,
          ),
          textAlign: TextAlign.center,
        )),
        const SizedBox(height: 20),

        // Current route info
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              const Icon(Icons.link, color: Colors.grey, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Route: ${Get.currentRoute}',
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 14,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNavigationSuggestions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Where would you like to go?',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: primaryBlack,
          ),
        ),
        const SizedBox(height: 16),

        // Suggestion cards
        Obx(() => ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: state.suggestions.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final suggestion = state.suggestions[index];
            return _buildSuggestionCard(suggestion);
          },
        )),
        const SizedBox(height: 20),

        // Additional actions
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: logic.goBack,
                icon: const Icon(Icons.arrow_back),
                label: const Text('Go Back'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: primaryRed,
                  side: const BorderSide(color: primaryRed),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: logic.goToHome,
                icon: const Icon(Icons.home),
                label: const Text('Go Home'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryRed,
                  foregroundColor: primaryWhite,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSuggestionCard(NavigationSuggestion suggestion) {
    return GestureDetector(
      onTap: () => logic.navigateToSuggestion(suggestion),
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
                suggestion.icon,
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
                    suggestion.title,
                    style: const TextStyle(
                      color: primaryBlack,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    suggestion.subtitle,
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

  @override
  void dispose() {
    Get.delete<NotFoundLogic>();
    super.dispose();
  }
}
