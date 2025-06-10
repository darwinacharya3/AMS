import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ems/core/app_colors.dart';

/// A collection of reusable widgets specifically for the registration screen.
class RegisterWidgets {
  /// Builds a styled text form field for registration forms
  static Widget buildTextFormField({
    required TextEditingController controller,
    required FocusNode focusNode,
    required String hintText,
    required IconData prefixIcon,
    required String? Function(String?) validator,
    bool obscureText = false,
    bool hasSuffixIcon = false,
    Function()? onSuffixIconPressed,
    bool suffixIconIsVisible = true,
    TextInputAction textInputAction = TextInputAction.next,
    TextInputType keyboardType = TextInputType.text,
    TextCapitalization textCapitalization = TextCapitalization.none,
    Function(String)? onFieldSubmitted,
    Function()? onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        focusNode: focusNode,
        obscureText: obscureText,
        textInputAction: textInputAction,
        keyboardType: keyboardType,
        textCapitalization: textCapitalization,
        autocorrect: false,
        enableSuggestions: !obscureText,
        onFieldSubmitted: onFieldSubmitted,
        validator: validator,
        onTap: onTap,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TextStyle(color: Colors.grey.shade400),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          border: InputBorder.none,
          errorStyle: TextStyle(
            color: Colors.red.shade700,
            fontSize: 12,
            height: 0.8,
          ),
          prefixIcon: Icon(
            prefixIcon,
            color: Colors.grey.shade500,
            size: 20,
          ),
          suffixIcon: hasSuffixIcon
              ? IconButton(
                  icon: Icon(
                    suffixIconIsVisible ? Icons.visibility : Icons.visibility_off,
                    color: Colors.grey.shade400,
                    semanticLabel: suffixIconIsVisible ? 'Hide password' : 'Show password',
                  ),
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    if (onSuffixIconPressed != null) {
                      onSuffixIconPressed();
                    }
                  },
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  splashRadius: 20,
                )
              : null,
          suffixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 40),
        ),
      ),
    );
  }

  /// Builds an error message display
  static Widget buildErrorMessage(String message) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 20, color: Colors.red.shade700),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 14,
                color: Colors.red.shade700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds password strength indicators
  static Widget buildPasswordStrengthIndicators({
    required bool hasMinLength,
    required bool hasUpperCase,
    required bool hasNumber,
    required bool hasSpecialChar,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Your password must have:',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          buildStrengthIndicator(
            'At least 8 characters',
            hasMinLength,
          ),
          buildStrengthIndicator(
            'At least one uppercase letter (A-Z)',
            hasUpperCase,
          ),
          buildStrengthIndicator(
            'At least one number (0-9)',
            hasNumber,
          ),
          buildStrengthIndicator(
            'At least one special character (!@#\$%^&*)',
            hasSpecialChar,
          ),
        ],
      ),
    );
  }

  /// Individual password strength indicator
  static Widget buildStrengthIndicator(String text, bool isMet) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(
            isMet ? Icons.check_circle : Icons.circle_outlined,
            color: isMet ? Colors.green : Colors.grey.shade400,
            size: 16,
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              color: isMet ? Colors.green.shade800 : Colors.grey.shade700,
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the register button
  static Widget buildRegisterButton({
    required Function() onPressed,
    required bool isLoading,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryBlue,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          elevation: 0,
          disabledBackgroundColor: AppColors.primaryBlue.withOpacity(0.5),
        ),
        child: const Text(
          'Create Account',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  /// Builds the "already have account" text
  static Widget buildAlreadyHaveAccountText({
    required Function() onLoginPressed,
    required bool isSmallScreen,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "Already have an account? ",
          style: TextStyle(
            color: Colors.black,
            fontSize: isSmallScreen ? 12 : 14,
          ),
        ),
        GestureDetector(
          onTap: () {
            HapticFeedback.selectionClick();
            onLoginPressed();
          },
          child: Padding(
            padding: const EdgeInsets.all(4.0), // Increased tap target
            child: Text(
              "Sign in",
              style: TextStyle(
                color: AppColors.accentPink,
                fontSize: isSmallScreen ? 12 : 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Builds the loading overlay
  static Widget buildLoadingOverlay() {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withOpacity(0.3),
        child: Center(
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const CircularProgressIndicator(),
          ),
        ),
      ),
    );
  }
}