// lib/presentation/widgets/common/custom_button.dart
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';

enum ButtonVariant { primary, secondary, outline, text, danger }
enum ButtonSize { small, medium, large }

class CustomButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final ButtonVariant variant;
  final ButtonSize size;
  final IconData? icon;
  final bool isLoading;
  final bool isFullWidth;
  final Color? customColor;

  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.variant = ButtonVariant.primary,
    this.size = ButtonSize.medium,
    this.icon,
    this.isLoading = false,
    this.isFullWidth = false,
    this.customColor,
  });

  // Factory constructors for common button types
  factory CustomButton.primary({
    required String text,
    required VoidCallback? onPressed,
    IconData? icon,
    bool isLoading = false,
    bool isFullWidth = false,
    ButtonSize size = ButtonSize.medium,
  }) {
    return CustomButton(
      text: text,
      onPressed: onPressed,
      variant: ButtonVariant.primary,
      icon: icon,
      isLoading: isLoading,
      isFullWidth: isFullWidth,
      size: size,
    );
  }

  factory CustomButton.secondary({
    required String text,
    required VoidCallback? onPressed,
    IconData? icon,
    bool isLoading = false,
    bool isFullWidth = false,
    ButtonSize size = ButtonSize.medium,
  }) {
    return CustomButton(
      text: text,
      onPressed: onPressed,
      variant: ButtonVariant.secondary,
      icon: icon,
      isLoading: isLoading,
      isFullWidth: isFullWidth,
      size: size,
    );
  }

  factory CustomButton.outline({
    required String text,
    required VoidCallback? onPressed,
    IconData? icon,
    bool isLoading = false,
    bool isFullWidth = false,
    ButtonSize size = ButtonSize.medium,
  }) {
    return CustomButton(
      text: text,
      onPressed: onPressed,
      variant: ButtonVariant.outline,
      icon: icon,
      isLoading: isLoading,
      isFullWidth: isFullWidth,
      size: size,
    );
  }

  factory CustomButton.danger({
    required String text,
    required VoidCallback? onPressed,
    IconData? icon,
    bool isLoading = false,
    bool isFullWidth = false,
    ButtonSize size = ButtonSize.medium,
  }) {
    return CustomButton(
      text: text,
      onPressed: onPressed,
      variant: ButtonVariant.danger,
      icon: icon,
      isLoading: isLoading,
      isFullWidth: isFullWidth,
      size: size,
    );
  }

  @override
  State<CustomButton> createState() => _CustomButtonState();
}

class _CustomButtonState extends State<CustomButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 100),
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

  ButtonStyle get _buttonStyle {
    final isEnabled = widget.onPressed != null && !widget.isLoading;
    
    switch (widget.variant) {
      case ButtonVariant.primary:
        return ElevatedButton.styleFrom(
          backgroundColor: widget.customColor ?? AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          disabledBackgroundColor: AppColors.primary.withOpacity(0.3),
          disabledForegroundColor: AppColors.onPrimary.withOpacity(0.5),
          elevation: isEnabled ? 2 : 0,
          shadowColor: AppColors.shadowDark,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_borderRadius),
          ),
          padding: _padding,
          minimumSize: Size(_minWidth, _height),
        );
        
      case ButtonVariant.secondary:
        return ElevatedButton.styleFrom(
          backgroundColor: AppColors.surfaceVariantDark,
          foregroundColor: AppColors.onSurfaceVariantDark,
          disabledBackgroundColor: AppColors.surfaceVariantDark.withOpacity(0.3),
          disabledForegroundColor: AppColors.onSurfaceVariantDark.withOpacity(0.5),
          elevation: isEnabled ? 1 : 0,
          shadowColor: AppColors.shadowDark,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_borderRadius),
          ),
          padding: _padding,
          minimumSize: Size(_minWidth, _height),
        );
        
      case ButtonVariant.outline:
        return OutlinedButton.styleFrom(
          foregroundColor: widget.customColor ?? AppColors.primary,
          disabledForegroundColor: AppColors.primary.withOpacity(0.5),
          side: BorderSide(
            color: isEnabled 
                ? (widget.customColor ?? AppColors.primary)
                : AppColors.primary.withOpacity(0.3),
            width: 1.5,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_borderRadius),
          ),
          padding: _padding,
          minimumSize: Size(_minWidth, _height),
        );
        
      case ButtonVariant.text:
        return TextButton.styleFrom(
          foregroundColor: widget.customColor ?? AppColors.primary,
          disabledForegroundColor: AppColors.primary.withOpacity(0.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_borderRadius),
          ),
          padding: _padding,
          minimumSize: Size(_minWidth, _height),
        );
        
      case ButtonVariant.danger:
        return ElevatedButton.styleFrom(
          backgroundColor: AppColors.deleteAction,
          foregroundColor: AppColors.onPrimary,
          disabledBackgroundColor: AppColors.deleteAction.withOpacity(0.3),
          disabledForegroundColor: AppColors.onPrimary.withOpacity(0.5),
          elevation: isEnabled ? 2 : 0,
          shadowColor: AppColors.shadowDark,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_borderRadius),
          ),
          padding: _padding,
          minimumSize: Size(_minWidth, _height),
        );
    }
  }

  double get _borderRadius {
    switch (widget.size) {
      case ButtonSize.small:
        return AppDimensions.radiusSmall;
      case ButtonSize.medium:
        return AppDimensions.radiusMedium;
      case ButtonSize.large:
        return AppDimensions.radiusLarge;
    }
  }

  EdgeInsets get _padding {
    switch (widget.size) {
      case ButtonSize.small:
        return const EdgeInsets.symmetric(
          horizontal: AppDimensions.paddingMedium,
          vertical: AppDimensions.paddingSmall,
        );
      case ButtonSize.medium:
        return const EdgeInsets.symmetric(
          horizontal: AppDimensions.paddingLarge,
          vertical: AppDimensions.paddingMedium,
        );
      case ButtonSize.large:
        return const EdgeInsets.symmetric(
          horizontal: AppDimensions.paddingExtraLarge,
          vertical: AppDimensions.paddingLarge,
        );
    }
  }

  double get _height {
    switch (widget.size) {
      case ButtonSize.small:
        return AppDimensions.buttonHeightSmall;
      case ButtonSize.medium:
        return AppDimensions.buttonHeightMedium;
      case ButtonSize.large:
        return AppDimensions.buttonHeightLarge;
    }
  }

  double get _minWidth {
    return widget.isFullWidth ? double.infinity : 0;
  }

  double get _fontSize {
    switch (widget.size) {
      case ButtonSize.small:
        return 14;
      case ButtonSize.medium:
        return 16;
      case ButtonSize.large:
        return 18;
    }
  }

  double get _iconSize {
    switch (widget.size) {
      case ButtonSize.small:
        return AppDimensions.iconExtraSmall;
      case ButtonSize.medium:
        return AppDimensions.iconSmall;
      case ButtonSize.large:
        return AppDimensions.iconMedium;
    }
  }

  @override
  Widget build(BuildContext context) {
    final button = _buildButton();
    
    if (widget.isFullWidth) {
      return SizedBox(
        width: double.infinity,
        child: button,
      );
    }
    
    return button;
  }

  Widget _buildButton() {
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: GestureDetector(
            onTapDown: (_) => _animationController.forward(),
            onTapUp: (_) => _animationController.reverse(),
            onTapCancel: () => _animationController.reverse(),
            child: _buildButtonByVariant(),
          ),
        );
      },
    );
  }

  Widget _buildButtonByVariant() {
    final child = _buildButtonChild();
    
    switch (widget.variant) {
      case ButtonVariant.primary:
      case ButtonVariant.secondary:
      case ButtonVariant.danger:
        return ElevatedButton(
          onPressed: widget.isLoading ? null : widget.onPressed,
          style: _buttonStyle,
          child: child,
        );
        
      case ButtonVariant.outline:
        return OutlinedButton(
          onPressed: widget.isLoading ? null : widget.onPressed,
          style: _buttonStyle,
          child: child,
        );
        
      case ButtonVariant.text:
        return TextButton(
          onPressed: widget.isLoading ? null : widget.onPressed,
          style: _buttonStyle,
          child: child,
        );
    }
  }

  Widget _buildButtonChild() {
    if (widget.isLoading) {
      return SizedBox(
        height: _iconSize,
        width: _iconSize,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(
            widget.variant == ButtonVariant.outline || widget.variant == ButtonVariant.text
                ? (widget.customColor ?? AppColors.primary)
                : AppColors.onPrimary,
          ),
        ),
      );
    }

    final children = <Widget>[];
    
    if (widget.icon != null) {
      children.addAll([
        Icon(widget.icon, size: _iconSize),
        const SizedBox(width: AppDimensions.spaceSmall),
      ]);
    }
    
    children.add(
      Text(
        widget.text,
        style: TextStyle(
          fontSize: _fontSize,
          fontWeight: FontWeight.w600,
        ),
      ),
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: children,
    );
  }
}