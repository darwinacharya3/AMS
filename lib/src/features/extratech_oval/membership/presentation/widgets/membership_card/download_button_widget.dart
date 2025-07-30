// presentation/widgets/download_button_widget.dart
import 'package:flutter/material.dart';

class DownloadButtonWidget extends StatelessWidget {
  final VoidCallback onPressed;
  final bool isDownloading;
  final double progress;

  const DownloadButtonWidget({
    super.key,
    required this.onPressed,
    required this.isDownloading,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isDownloading ? null : onPressed,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isDownloading 
              ? Colors.white.withOpacity(0.1)
              : Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: Colors.white.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: isDownloading
          ? SizedBox(
              width: 20,
              height: 20,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: progress > 0 ? progress : null,
                    strokeWidth: 2,
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                  if (progress > 0)
                    Text(
                      '${(progress * 100).round()}%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 6,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
            )
          : const Icon(
              Icons.file_download_outlined,
              color: Colors.white,
              size: 20,
            ),
      ),
    );
  }
}
