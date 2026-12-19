import 'package:image_picker/image_picker.dart';

Future<String?> pickGalleryImage() async {
  final image = await ImagePicker().pickImage(source: ImageSource.gallery);
  return image?.path;
}
