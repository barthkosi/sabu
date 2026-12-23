import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../widgets/square_crop_page.dart';
import 'subscription_storage.dart';

typedef PickImage = Future<String?> Function(BuildContext context);

Future<String?> pickGalleryImage(BuildContext context) async {
  final image = await ImagePicker().pickImage(source: ImageSource.gallery);
  if (image == null || !context.mounted) return null;
  final cropped = await showSquareCropper(context, image.path);
  if (cropped == null) return null;
  final storage = await SubscriptionStorage.open();
  return storage.persistImage(cropped);
}
