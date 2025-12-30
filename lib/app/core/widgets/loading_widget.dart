import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Loading indicator widget
class LoadingWidget extends StatelessWidget {
  final String? message;
  final double size;
  final Color? color;
  final bool overlay;

  const LoadingWidget({
    super.key,
    this.message,
    this.size = 40,
    this.color,
    this.overlay = false,
  });

  /// Full screen loading overlay
  factory LoadingWidget.fullScreen({
    String? message,
    Color? color,
  }) {
    return LoadingWidget(
      message: message,
      overlay: true,
      color: color,
    );
  }

  /// Small inline loader
  factory LoadingWidget.small({
    Color? color,
  }) {
    return LoadingWidget(
      size: 20,
      color: color,
    );
  }

  @override
  Widget build(BuildContext context) {
    final loader = Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: size,
          height: size,
          child: CircularProgressIndicator(
            strokeWidth: size > 30 ? 4 : 2,
            valueColor: AlwaysStoppedAnimation<Color>(
              color ?? AppColors.primary,
            ),
          ),
        ),
        if (message != null) ...[
          const SizedBox(height: 16),
          Text(
            message!,
            style: TextStyle(
              fontSize: 14,
              color: color ?? AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );

    if (overlay) {
      return Container(
        color: Colors.black54,
        child: Center(
          child: Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: loader,
          ),
        ),
      );
    }

    return Center(child: loader);
  }

  /// Show loading dialog
  static Future<void> showDialog(
    BuildContext context, {
    String? message,
    bool barrierDismissible = false,
  }) {
    return showGeneralDialog(
      context: context,
      barrierDismissible: barrierDismissible,
      barrierColor: Colors.black54,
      pageBuilder: (context, anim1, anim2) {
        return LoadingWidget.fullScreen(message: message);
      },
    );
  }

  /// Hide loading dialog
  static void hideDialog(BuildContext context) {
    Navigator.of(context).pop();
  }
}
