import 'dart:io';

import 'package:flutter/material.dart';

import '../services/subscription_storage.dart';

class StoredIconImage extends StatelessWidget {
  final String path;
  final BoxFit fit;

  const StoredIconImage({
    super.key,
    required this.path,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    final resolved = SubscriptionStorage.resolveStoredPath(path);
    return Image.file(
      File(resolved),
      fit: fit,
      errorBuilder: (context, error, stackTrace) => const SizedBox.expand(),
    );
  }
}
