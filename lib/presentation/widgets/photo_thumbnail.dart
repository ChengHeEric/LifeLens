import 'dart:io';
import 'package:flutter/material.dart';

class PhotoThumbnail extends StatelessWidget {
  final String path;
  final double width;
  final double height;
  final double borderRadius;

  const PhotoThumbnail({
    super.key,
    required this.path,
    this.width = 60,
    this.height = 60,
    this.borderRadius = 6,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(
        width: width,
        height: height,
        child: Image.file(
          File(path),
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: theme.colorScheme.surfaceContainerHighest,
              child: Icon(
                Icons.broken_image,
                size: width * 0.4,
                color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
              ),
            );
          },
          frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
            if (frame == null) {
              return Container(
                color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                child: Center(
                  child: SizedBox(
                    width: width * 0.3,
                    height: height * 0.3,
                    child: const CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              );
            }
            return child;
          },
        ),
      ),
    );
  }
}
