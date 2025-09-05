import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_shadows.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/constants/design_constants.dart';

/// Create itinerary button matching Figma specifications
class CreateItineraryButton extends StatefulWidget {
  final VoidCallback? onPressed;

  const CreateItineraryButton({
    super.key,
    this.onPressed,
  });

  @override
  State<CreateItineraryButton> createState() => _CreateItineraryButtonState();
}

class _CreateItineraryButtonState extends State<CreateItineraryButton>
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
      end: 0.95,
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
    if (widget.onPressed != null) {
      widget.onPressed!();
    } else {
      // Navigate to chat screen (placeholder)
      debugPrint('Navigate to chat screen');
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
              width: DesignConstants.buttonWidth,
              height: DesignConstants.buttonHeight,
              decoration: BoxDecoration(
                color: AppColors.primaryButton,
                borderRadius: BorderRadius.circular(DesignConstants.buttonRadius),
                boxShadow: _isPressed ? [] : AppShadows.buttonShadows,
              ),
              child: const Center(
                child: Text(
                  'Create My Itinerary',
                  style: AppTextStyles.buttonText,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}