import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/services/connectivity_service.dart';
import '../../../../core/services/permission_service.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../orders/presentation/providers/orders_provider.dart';
import '../providers/image_submission_provider.dart';
import '../widgets/image_slot.dart';

class ImageSubmissionPage extends StatefulWidget {
  const ImageSubmissionPage({super.key, required this.orderId});

  final String orderId;

  @override
  State<ImageSubmissionPage> createState() => _ImageSubmissionPageState();
}

class _ImageSubmissionPageState extends State<ImageSubmissionPage> {
  final _notesController = TextEditingController();
  final _notesFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    context.read<ImageSubmissionProvider>().bindOrder(widget.orderId);
  }

  @override
  void dispose() {
    _notesController.dispose();
    _notesFocus.dispose();
    super.dispose();
  }

  Future<bool> _confirmLeave() async {
    final provider = context.read<ImageSubmissionProvider>();
    if (provider.isSubmitting) return false;
    if (!provider.hasUnsavedImages) return true;
    return ConfirmationDialog.show(
      context,
      title: 'Discard submission?',
      message: 'Your notes and uploaded images will be lost.',
      confirmLabel: 'Discard',
      cancelLabel: 'Keep editing',
      destructive: true,
    );
  }

  Future<void> _addOrReplace(int index) async {
    final provider = context.read<ImageSubmissionProvider>();
    final choice = await ImageSourceSheet.show(context);
    if (choice == null || !mounted) return;

    final source = choice == ImageSourceChoice.camera
        ? ImageSourceType.camera
        : ImageSourceType.gallery;
    final permission = await provider.ensurePermission(source);
    if (!mounted) return;

    if (permission == AppPermissionResult.denied) {
      _permissionMessage(
        source == ImageSourceType.camera
            ? 'Camera access is needed to take order photos.'
            : 'Photo library access is needed to choose images.',
        openSettings: false,
      );
      return;
    }
    if (permission == AppPermissionResult.permanentlyDenied) {
      _permissionMessage(
        'Permission was permanently denied. Enable it in Settings to continue.',
        openSettings: true,
      );
      return;
    }

    await provider.pickForSlot(index, source);
  }

  Future<void> _permissionMessage(
    String message, {
    required bool openSettings,
  }) async {
    final goSettings = openSettings
        ? await ConfirmationDialog.show(
            context,
            title: 'Permission required',
            message: message,
            confirmLabel: 'Open settings',
            cancelLabel: 'Not now',
          )
        : false;
    if (!mounted) return;
    if (goSettings) {
      await context.read<ImageSubmissionProvider>().openSettings();
    } else if (!openSettings) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _delete(int index) async {
    final confirmed = await ConfirmationDialog.show(
      context,
      title: 'Remove this image?',
      message: 'This image will be removed from the submission.',
      confirmLabel: 'Remove',
      destructive: true,
    );
    if (confirmed && mounted) {
      context.read<ImageSubmissionProvider>().removeSlot(index);
    }
  }

  Future<void> _submit() async {
    final provider = context.read<ImageSubmissionProvider>();
    provider.setNotes(_notesController.text);
    final count = provider.uploadedCount;
    final confirmed = await ConfirmationDialog.show(
      context,
      title: 'Ready to submit',
      message: 'Once submitted, these images will be attached to the order.',
      confirmLabel: 'Submit',
    );
    if (!confirmed || !mounted) return;

    final success = await provider.submit();
    if (!mounted) return;
    if (success) {
      context.read<OrdersProvider>().removeOrder(widget.orderId);
      context.go('/orders/${widget.orderId}/success', extra: {'count': count});
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ImageSubmissionProvider>();
    final online = context.watch<ConnectivityService>().isOnline;
    final colors = context.colors;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final leave = await _confirmLeave();
        if (!context.mounted) return;
        if (leave) context.pop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Upload order images'),
          leading: IconButton(
            tooltip: 'Back',
            onPressed: () async {
              final leave = await _confirmLeave();
              if (!context.mounted) return;
              if (leave) context.pop();
            },
            icon: const Icon(Icons.arrow_back),
          ),
        ),
        body: Stack(
          children: [
            Column(
              children: [
                if (!online) const OfflineBanner(),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.pageHorizontal,
                      AppSpacing.sm,
                      AppSpacing.pageHorizontal,
                      AppSpacing.xxl,
                    ),
                    children: [
                      _NotesField(
                        controller: _notesController,
                        focusNode: _notesFocus,
                        enabled: !provider.isSubmitting,
                        onChanged: provider.setNotes,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        'Add ${AppConstants.minImageCount}–${AppConstants.maxImageCount} photos',
                        style: context.texts.bodyMedium?.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        provider.progressLabel,
                        style: context.texts.titleMedium?.copyWith(
                          color: provider.canSubmit
                              ? colors.success
                              : colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      for (final slot in provider.slots) ...[
                        ImageSlot(
                          image: slot,
                          onAdd: () => _addOrReplace(slot.slotIndex),
                          onReplace: () => _addOrReplace(slot.slotIndex),
                          onDelete: () => _delete(slot.slotIndex),
                          onPreview: () {
                            if (slot.path == null) return;
                            context.push(
                              '/orders/${widget.orderId}/images/preview',
                              extra: {
                                'path': slot.path,
                                'title': 'Image ${slot.slotIndex + 1}',
                              },
                            );
                          },
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],
                      if (provider.canAddSlot)
                        AppButton(
                          label: 'Add another photo',
                          icon: Icons.add_a_photo_outlined,
                          variant: AppButtonVariant.secondary,
                          onPressed: provider.addSlot,
                        ),
                      if (provider.phase == SubmissionPhase.error &&
                          provider.errorMessage != null) ...[
                        const SizedBox(height: AppSpacing.md),
                        ErrorState(
                          title: 'Upload failed',
                          message: provider.errorMessage!,
                          onRetry: () {
                            provider.clearSubmissionError();
                            _submit();
                          },
                        ),
                      ],
                    ],
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.pageHorizontal,
                      AppSpacing.sm,
                      AppSpacing.pageHorizontal,
                      AppSpacing.md,
                    ),
                    child: AppButton(
                      label: provider.canSubmit
                          ? 'Submit'
                          : 'Upload at least ${AppConstants.minImageCount} images',
                      onPressed: provider.canSubmit && online ? _submit : null,
                    ),
                  ),
                ),
              ],
            ),
            if (provider.isSubmitting)
              ColoredBox(
                color: colors.textPrimary.withValues(alpha: 0.52),
                child: AppLoader(
                  title: 'Submitting...',
                  label: 'Uploading ${provider.uploadedCount} images',
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NotesField extends StatelessWidget {
  const _NotesField({
    required this.controller,
    required this.focusNode,
    required this.enabled,
    required this.onChanged,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool enabled;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Notes', style: context.texts.titleSmall),
        const SizedBox(height: AppSpacing.xs),
        Container(
          width: double.infinity,
          height: 112,
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: AppRadius.borderMd,
            border: Border.all(color: colors.border),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            enabled: enabled,
            onChanged: onChanged,
            maxLines: null,
            expands: true,
            textAlignVertical: TextAlignVertical.top,
            keyboardType: TextInputType.multiline,
            textInputAction: TextInputAction.newline,
            textCapitalization: TextCapitalization.sentences,
            style: context.texts.bodyLarge?.copyWith(
              color: colors.textPrimary,
            ),
            cursorColor: colors.accent,
            decoration: InputDecoration(
              isCollapsed: true,
              filled: true,
              fillColor: colors.surface,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
              hintText: 'Add notes for this order…',
              hintStyle: context.texts.bodyMedium?.copyWith(
                color: colors.textTertiary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
