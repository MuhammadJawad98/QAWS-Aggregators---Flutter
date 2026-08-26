import 'package:flutter/material.dart';

import '../../domain/entities/order_photo.dart';
import '../widgets/order_photo_view.dart';

class OrderPhotoPreviewPage extends StatelessWidget {
  const OrderPhotoPreviewPage({super.key, required this.photo});

  final OrderPhoto photo;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          photo.filename,
          style: const TextStyle(color: Colors.white),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return InteractiveViewer(
              minScale: 1,
              maxScale: 4,
              child: SizedBox(
                width: constraints.maxWidth,
                height: constraints.maxHeight,
                child: OrderPhotoView(photo: photo, fit: BoxFit.contain),
              ),
            );
          },
        ),
      ),
    );
  }
}
