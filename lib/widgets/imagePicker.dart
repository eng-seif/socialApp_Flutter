import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class PickImage extends StatefulWidget {
  final ValueChanged<XFile> onPicked;

  const PickImage({super.key, required this.onPicked});

  @override
  State<PickImage> createState() => _PickImageState();
}

class _PickImageState extends State<PickImage> {
  Uint8List? imageBytes;

  Future<void> pickImage() async {
    final XFile? file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
    );
    if (file == null) return; // المستخدم قفل من غير ما يختار

    final bytes = await file.readAsBytes();
    if (!mounted) return;
    widget.onPicked(file);

    setState(() {
      imageBytes = bytes;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (imageBytes != null)
          Image.memory(
            imageBytes!,
            height: 200,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
        ElevatedButton.icon(
          onPressed: pickImage,
          icon: const Icon(Icons.image),
          label: const Text("Choose Image"),
        ),
      ],
    );
  }
}
