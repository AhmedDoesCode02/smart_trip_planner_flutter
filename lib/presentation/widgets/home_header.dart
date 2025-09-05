import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/constants/design_constants.dart';

/// Header component with user greeting and circular avatar
class HomeHeader extends StatelessWidget {
  final String userName;

  const HomeHeader({
    super.key,
    required this.userName,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 59, // Height from Figma design
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Greeting text
          Text(
            'Hey $userName 👋',
            style: AppTextStyles.headerGreeting,
          ),
          
          // Circular avatar with user initial
          GestureDetector(
            onTap: () {
              // Future profile features placeholder
              debugPrint('Avatar tapped - profile features coming soon');
            },
            child: Container(
              width: DesignConstants.avatarSize,
              height: DesignConstants.avatarSize,
              decoration: const BoxDecoration(
                color: AppColors.primary, // Dark green background
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  userName.isNotEmpty ? userName[0].toUpperCase() : 'U',
                  style: AppTextStyles.avatarText,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}