import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_shadows.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/constants/design_constants.dart';
import '../../domain/entities/itinerary.dart';

/// Individual saved itinerary card with gradient border and status dot
class SavedItineraryCard extends StatefulWidget {
  final Itinerary itinerary;
  final VoidCallback? onTap;

  const SavedItineraryCard({
    super.key,
    required this.itinerary,
    this.onTap,
  });

  @override
  State<SavedItineraryCard> createState() => _SavedItineraryCardState();
}

class _SavedItineraryCardState extends State<SavedItineraryCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: DesignConstants.shortAnimation,
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.98,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    setState(() {
      _isPressed = true;
    });
    _animationController.forward();
  }

  void _handleTapUp(TapUpDetails details) {
    setState(() {
      _isPressed = false;
    });
    _animationController.reverse();
  }

  void _handleTapCancel() {
    setState(() {
      _isPressed = false;
    });
    _animationController.reverse();
  }

  void _handleTap() {
    if (widget.onTap != null) {
      widget.onTap!();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      onTap: _handleTap,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Container(
              width: DesignConstants.itineraryCardWidth,
              height: DesignConstants.itineraryCardHeight,
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(DesignConstants.itineraryCardRadius),
                boxShadow: _isPressed ? AppShadows.lightShadows : AppShadows.cardShadows,
                border: Border.all(
                  color: _getGradientColor(),
                  width: 1.0,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                child: Row(
                  children: [
                    // Status dot
                    Container(
                      width: DesignConstants.statusDotSize,
                      height: DesignConstants.statusDotSize,
                      decoration: const BoxDecoration(
                        color: AppColors.accentGreen,
                        shape: BoxShape.circle,
                      ),
                    ),
                    
                    const SizedBox(width: 12.0),
                    
                    // Itinerary title (truncated)
                    Expanded(
                      child: Text(
                        widget.itinerary.title,
                        style: AppTextStyles.cardText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Color _getGradientColor() {
    // Cycle through gradient colors based on itinerary ID
    final index = widget.itinerary.id.hashCode % AppColors.gradientColors.length;
    return AppColors.gradientColors[index];
  }
}