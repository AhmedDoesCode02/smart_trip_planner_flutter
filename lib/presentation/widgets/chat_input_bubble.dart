import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_shadows.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/constants/design_constants.dart';

/// Chat input bubble with sample text and microphone icon
class ChatInputBubble extends StatelessWidget {
  const ChatInputBubble({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: DesignConstants.chatInputWidth,
      height: DesignConstants.chatInputHeight,
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(DesignConstants.cardRadius),
        boxShadow: AppShadows.cardShadows,
        border: Border.all(
          color: AppColors.gradientColors[0], // Subtle gradient border effect
          width: 0.5,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Stack(
          children: [
            // Sample text content
            const Align(
              alignment: Alignment.topLeft,
              child: Text(
                '7 days in Bali next April, 3 people, mid-range budget. We love beaches, temples, and local food experiences...',
                style: AppTextStyles.chatInput,
                maxLines: 6,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            
            // Microphone icon in top right
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                width: DesignConstants.microphoneIconSize,
                height: DesignConstants.microphoneIconSize,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.mic,
                  color: AppColors.white,
                  size: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}