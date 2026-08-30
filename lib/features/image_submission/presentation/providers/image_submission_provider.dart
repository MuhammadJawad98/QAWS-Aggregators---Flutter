import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/services/image_service.dart';
import '../../../../core/services/permission_service.dart';
import '../../domain/entities/order_image.dart';
import '../../domain/repositories/image_repository.dart';

enum ImageSourceType { camera, gallery }

enum SubmissionPhase { idle, submitting, success, error }

class ImageSubmissionProvider extends ChangeNotifier {
  ImageSubmissionProvider(
    this._imageRepository,
    this._imageService,
    this._permissionService, {
    required this.userId,
    ImagePicker? picker,
  }) : _picker = picker ?? ImagePicker();

  final ImageRepository _imageRepository;
  final ImageService _imageService;
  final PermissionService _permissionService;
  final ImagePicker _picker;
  final int userId;

  late String _orderId;
  List<OrderImage> _slots = List.generate(
    AppConstants.minImageCount,
    (index) => OrderImage(slotIndex: index, status: ImageSlotStatus.empty),
  );
  SubmissionPhase _phase = SubmissionPhase.idle;
  String? _errorMessage;
  String _notes = '';

  List<OrderImage> get slots => List.unmodifiable(_slots);
  SubmissionPhase get phase => _phase;
  String? get errorMessage => _errorMessage;
  String get notes => _notes;
  int get uploadedCount => _slots.where((slot) => slot.isReady).length;
  bool get canAddSlot => _slots.length < AppConstants.maxImageCount;
  bool get canSubmit =>
      uploadedCount >= AppConstants.minImageCount &&
      uploadedCount <= AppConstants.maxImageCount &&
      _phase != SubmissionPhase.submitting;
  bool get hasUnsavedImages => uploadedCount > 0 || _notes.trim().isNotEmpty;
  bool get isSubmitting => _phase == SubmissionPhase.submitting;

  String get progressLabel {
    if (uploadedCount >= AppConstants.minImageCount) {
      return '$uploadedCount of ${AppConstants.maxImageCount} photos ready';
    }
    return '$uploadedCount of ${AppConstants.minImageCount} photos required';
  }

  void bindOrder(String orderId) {
    _orderId = orderId;
  }

  void setNotes(String value) {
    if (_notes == value) return;
    _notes = value;
    notifyListeners();
  }

  Future<AppPermissionResult> ensurePermission(ImageSourceType source) {
    if (source == ImageSourceType.camera) {
      return _permissionService.requestCamera();
    }
    return _permissionService.requestGallery();
  }

  Future<bool> openSettings() => _permissionService.openSettings();

  void addSlot() {
    if (!canAddSlot) return;
    _slots = [
      ..._slots,
      OrderImage(slotIndex: _slots.length, status: ImageSlotStatus.empty),
    ];
    notifyListeners();
  }

  Future<void> pickForSlot(int index, ImageSourceType source) async {
    if (index < 0 || index >= _slots.length) return;
    _slots = _replace(
      index,
      _slots[index].copyWith(status: ImageSlotStatus.capturing),
    );
    notifyListeners();

    try {
      final xFile = await _picker.pickImage(
        source: source == ImageSourceType.camera
            ? ImageSource.camera
            : ImageSource.gallery,
        // Capture larger source; ImageService compresses for upload.
        imageQuality: 100,
        maxWidth: AppConstants.maxImageWidth.toDouble() * 1.25,
        maxHeight: AppConstants.maxImageHeight.toDouble() * 1.25,
      );
      if (xFile == null) {
        _slots = _replace(
          index,
          OrderImage(slotIndex: index, status: ImageSlotStatus.empty),
        );
        notifyListeners();
        return;
      }

      final prepared = await _imageService.prepareForUpload(File(xFile.path));
      _slots = _replace(
        index,
        OrderImage(
          slotIndex: index,
          status: ImageSlotStatus.uploaded,
          path: prepared.path,
        ),
      );
    } catch (error) {
      _slots = _replace(
        index,
        OrderImage(
          slotIndex: index,
          status: ImageSlotStatus.failed,
          errorMessage: ErrorMapper.userMessage(error),
        ),
      );
    }
    notifyListeners();
  }

  void removeSlot(int index) {
    if (index < 0 || index >= _slots.length) return;
    if (_slots.length > AppConstants.minImageCount) {
      final next = [..._slots]..removeAt(index);
      _slots = [
        for (var i = 0; i < next.length; i++)
          OrderImage(
            slotIndex: i,
            status: next[i].status,
            path: next[i].path,
            errorMessage: next[i].errorMessage,
          ),
      ];
    } else {
      _slots = _replace(
        index,
        OrderImage(slotIndex: index, status: ImageSlotStatus.empty),
      );
    }
    notifyListeners();
  }

  Future<bool> submit() async {
    if (!canSubmit) return false;
    _phase = SubmissionPhase.submitting;
    _errorMessage = null;
    notifyListeners();

    try {
      final paths = _slots
          .where((slot) => slot.isReady)
          .map((slot) => slot.path!)
          .toList();
      await _imageRepository.uploadImages(
        userId: userId,
        orderId: _orderId,
        imagePaths: paths,
        notes: _notes.trim(),
      );
      _phase = SubmissionPhase.success;
      notifyListeners();
      return true;
    } catch (error) {
      _phase = SubmissionPhase.error;
      _errorMessage = ErrorMapper.userMessage(error);
      notifyListeners();
      return false;
    }
  }

  void clearSubmissionError() {
    if (_phase == SubmissionPhase.error) {
      _phase = SubmissionPhase.idle;
      _errorMessage = null;
      notifyListeners();
    }
  }

  List<OrderImage> _replace(int index, OrderImage next) {
    final copy = [..._slots];
    copy[index] = next;
    return copy;
  }
}
