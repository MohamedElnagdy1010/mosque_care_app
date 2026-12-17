import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:mosque_care_app/core/theme/khadem_colors.dart';
import 'package:mosque_care_app/core/widgets/photo_frame.dart';
import 'package:image_picker/image_picker.dart';

class InventoryPhotoGrid extends StatelessWidget {
  const InventoryPhotoGrid({super.key, required this.photos, this.onRemove})
    : photoUrls = const [];

  const InventoryPhotoGrid.network({super.key, required this.photoUrls})
    : photos = const [],
      onRemove = null;

  final List<XFile> photos;
  final List<String> photoUrls;
  final ValueChanged<String>? onRemove;

  void _previewPhoto(BuildContext context, ImageProvider image) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            title: const Text('معاينة الصورة'),
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
          ),
          body: Center(
            child: InteractiveViewer(
              minScale: 0.5,
              maxScale: 5,
              child: Image(
                image: image,
                fit: BoxFit.contain,
                errorBuilder: (_, error, stackTrace) {
                  return const Text(
                    'تعذر عرض الصورة',
                    style: TextStyle(color: Colors.white),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isRemote = photoUrls.isNotEmpty;
    final count = isRemote ? photoUrls.length : photos.length;
    if (count == 0) {
      return const SizedBox.shrink();
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: count,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemBuilder: (context, index) {
        final path = isRemote ? photoUrls[index] : photos[index].path;
        final ImageProvider image = isRemote || kIsWeb
            ? NetworkImage(path)
            : FileImage(File(path));

        return Stack(
          key: ValueKey(path),
          fit: StackFit.expand,
          children: [
            Semantics(
              label: 'معاينة الصورة ${index + 1}',
              button: true,
              child: GestureDetector(
                onTap: () => _previewPhoto(context, image),
                child: PhotoFrame(
                  radius: 12,
                  child: Image(
                    image: ResizeImage.resizeIfNeeded(400, null, image),
                    fit: BoxFit.cover,
                    errorBuilder: (_, error, stackTrace) {
                      return const ColoredBox(
                        color: KhademColors.tint,
                        child: Center(
                          child: Icon(
                            Icons.broken_image_outlined,
                            color: Colors.grey,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            if (onRemove != null)
              PositionedDirectional(
                top: 4,
                end: 4,
                child: Material(
                  color: Colors.black54,
                  shape: const CircleBorder(),
                  child: IconButton(
                    tooltip: 'حذف الصورة',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 32,
                      minHeight: 32,
                    ),
                    iconSize: 20,
                    color: Colors.white,
                    onPressed: () => onRemove!(path),
                    icon: const Icon(Icons.close),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
