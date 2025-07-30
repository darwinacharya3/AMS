import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ems/src/core/constants/app_colors.dart';

/// A collection of reusable widgets specifically for the AMS login screen.
class AmsLoginWidgets {
  /// Builds an error message display
  static Widget buildErrorMessage(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, color: Colors.red.shade700, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: Colors.red.shade700,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds email/username field with validation
  static Widget buildEmailField({
    required TextEditingController controller,
    required FocusNode focusNode,
    required FocusNode nextFocusNode,
    required String? Function(String?) validator,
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
        keyboardType: TextInputType.emailAddress,
        textInputAction: TextInputAction.next,
        autocorrect: false,
        enableSuggestions: true,
        onFieldSubmitted: (_) {
          FocusScope.of(nextFocusNode.context!).requestFocus(nextFocusNode);
        },
        validator: validator,
        decoration: InputDecoration(
          hintText: 'Email or Username',
          hintStyle: TextStyle(color: Colors.grey.shade400),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          border: InputBorder.none,
          errorStyle: const TextStyle(
            color: Colors.red,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  /// Builds password field with validation
  static Widget buildPasswordField({
    required TextEditingController controller,
    required FocusNode focusNode,
    required bool obscureText,
    required Function() onToggleObscureText,
    required String? Function(String?) validator,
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
        textInputAction: TextInputAction.done,
        onFieldSubmitted: (_) {
          // Just dismiss the keyboard without triggering login
          FocusScope.of(focusNode.context!).unfocus();
        },
        validator: validator,
        decoration: InputDecoration(
          hintText: 'Password',
          hintStyle: TextStyle(color: Colors.grey.shade400),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          border: InputBorder.none,
          suffixIcon: IconButton(
            icon: Icon(
              obscureText ? Icons.visibility_off : Icons.visibility,
              color: Colors.grey.shade400,
              semanticLabel: obscureText ? 'Show password' : 'Hide password',
            ),
            onPressed: () {
              HapticFeedback.selectionClick();
              onToggleObscureText();
            },
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            splashRadius: 20,
          ),
          suffixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 40),
          errorStyle: const TextStyle(
            color: Colors.red,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  /// Builds remember me checkbox and forgot password link
  static Widget buildRememberMeAndForgotPassword({
    required bool rememberMe,
    required ValueChanged<bool?> onRememberMeChanged,
    required VoidCallback onForgotPasswordPressed,
    required bool isSmallScreen,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Remember me checkbox - wrapped in MergeSemantics for accessibility
        MergeSemantics(
          child: Row(
            children: [
              Transform.scale(
                scale: isSmallScreen ? 0.9 : 1.0,
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: Checkbox(
                    value: rememberMe,
                    onChanged: (value) {
                      HapticFeedback.selectionClick();
                      onRememberMeChanged(value);
                    },
                    activeColor: AppColors.primaryBlue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  onRememberMeChanged(!rememberMe);
                },
                child: Text(
                  'Remember me',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: isSmallScreen ? 12 : 14,
                  ),
                ),
              ),
            ],
          ),
        ),
        
        // Forgot password link
        TextButton(
          onPressed: () {
            HapticFeedback.selectionClick();
            onForgotPasswordPressed();
          },
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            'Forgot password',
            style: TextStyle(
              color: Colors.black,
              fontSize: isSmallScreen ? 12 : 14,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ],
    );
  }

  /// Builds login button
  static Widget buildLoginButton({
    required VoidCallback onPressed,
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
        child: isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
              )
            : const Text(
                'Login',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }

  /// Builds register now text
  static Widget buildRegisterNowText({
    required VoidCallback onRegisterPressed,
    required bool isSmallScreen,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "Don't have an account? ",
          style: TextStyle(
            color: Colors.black,
            fontSize: isSmallScreen ? 12 : 14,
          ),
        ),
        GestureDetector(
          onTap: () {
            HapticFeedback.selectionClick();
            onRegisterPressed();
          },
          child: Text(
            "Register now!",
            style: TextStyle(
              color: AppColors.accentPink,
              fontSize: isSmallScreen ? 12 : 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}