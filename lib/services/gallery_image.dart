import 'package:image_picker/image_picker.dart';

import 'subscription_storage.dart';

Future<String?> pickGalleryImage() async {
  final image = await ImagePicker().pickImage(source: ImageSource.gallery);
  if (image == null) return null;
  final storage = await SubscriptionStorage.open();
  return storage.persistImage(image.path);
}
