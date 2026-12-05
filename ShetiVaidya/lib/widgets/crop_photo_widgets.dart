import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sheti_vaidya/models/models.dart';
import 'package:sheti_vaidya/theme/app_theme.dart';
import 'package:sheti_vaidya/widgets/local_image_view.dart';
import 'package:sheti_vaidya/widgets/minimal_ui.dart';

/// Compact rounded thumbnail representing an attached crop photo, tappable to zoom.
class CropPhotoThumbnail extends StatelessWidget {
  const CropPhotoThumbnail({
    super.key,
    required this.photo,
    required this.onTap,
    this.onRemove,
    this.width = 104,
    this.height = 88,
  });

  final CropPhotoDraft photo;
  final VoidCallback onTap;
  final VoidCallback? onRemove;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final hasFile = photo.localPath != null;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            width: width,
            height: height,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              gradient: hasFile
                  ? null
                  : LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        photo.tintColor.withValues(alpha: 0.14),
                        AppColors.surfaceFaint,
                      ],
                    ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: hasFile
                ? Stack(
                    fit: StackFit.expand,
                    children: [
                      buildLocalImageView(path: photo.localPath!),
                      Positioned(
                        right: 6,
                        bottom: 6,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.48),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.zoom_in_rounded,
                            size: 14,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  )
                : Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Icon(photo.icon, size: 20, color: photo.tintColor),
                            const Icon(
                              Icons.zoom_in_rounded,
                              size: 16,
                              color: AppColors.textSecondary,
                            ),
                          ],
                        ),
                        Text(
                          photo.titleMarathi,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                            height: 1.25,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ),
        if (onRemove != null)
          Positioned(
            top: -6,
            right: -6,
            child: GestureDetector(
              onTap: onRemove,
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: AppColors.textPrimary,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.background, width: 1.5),
                ),
                child: const Icon(
                  Icons.close_rounded,
                  size: 13,
                  color: Colors.white,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Interactive visual preview card rendered inside chat bubbles for shared crop photos.
class ChatPhotoCard extends StatelessWidget {
  const ChatPhotoCard({
    super.key,
    required this.photo,
    required this.onTap,
    this.isFarmer = true,
  });

  final CropPhotoDraft photo;
  final VoidCallback onTap;
  final bool isFarmer;

  @override
  Widget build(BuildContext context) {
    final hasFile = photo.localPath != null;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isFarmer
              ? Colors.white.withValues(alpha: 0.16)
              : AppColors.background,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isFarmer ? Colors.white24 : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 44,
                height: 44,
                color: isFarmer
                    ? Colors.white.withValues(alpha: 0.2)
                    : photo.tintColor.withValues(alpha: 0.14),
                child: hasFile
                    ? buildLocalImageView(path: photo.localPath!)
                    : Icon(
                        photo.icon,
                        color: isFarmer ? Colors.white : photo.tintColor,
                        size: 22,
                      ),
              ),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    photo.titleMarathi,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: isFarmer ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    'पाहण्यासाठी टॅप करा • ${photo.symptomTagMarathi}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5,
                      color: isFarmer
                          ? Colors.white.withValues(alpha: 0.8)
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Icon(
              Icons.open_in_full_rounded,
              size: 14,
              color: isFarmer ? Colors.white70 : AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

/// Opens a rounded mobile bottom sheet supporting Camera, Gallery, and sample crop photos.
Future<CropPhotoDraft?> showCropPhotoPickerSheet({
  required BuildContext context,
  required List<CropPhotoDraft> options,
}) {
  return showModalBottomSheet<CropPhotoDraft>(
    context: context,
    backgroundColor: AppColors.background,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
    ),
    builder: (sheetContext) {
      Future<void> pickFromDevice(ImageSource source) async {
        try {
          final picked = await ImagePicker().pickImage(
            source: source,
            imageQuality: 82,
            maxWidth: 1600,
          );
          if (picked == null || !sheetContext.mounted) return;
          Navigator.of(sheetContext).pop(
            CropPhotoDraft(
              id: 'device_${DateTime.now().millisecondsSinceEpoch}',
              titleMarathi: source == ImageSource.camera
                  ? 'कॅमेरा फोटो'
                  : 'गॅलरी फोटो',
              symptomTagMarathi: 'शेतकरी अपलोड फोटो',
              tintColor: AppColors.primary,
              icon: Icons.photo_camera_outlined,
              localPath: picked.path,
            ),
          );
        } catch (_) {
          if (!sheetContext.mounted) return;
          ScaffoldMessenger.of(sheetContext).showSnackBar(
            const SnackBar(
              content: Text(
                'कॅमेरा किंवा गॅलरी उपलब्ध नाही — खालील नमुना फोटो निवडा.',
              ),
            ),
          );
        }
      }

      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'पिकाचा फोटो निवडा',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'फोनच्या कॅमेऱ्यातून फोटो काढा, गॅलरीतून निवडा किंवा नमुना फोटो वापरा.',
                style: TextStyle(
                  fontSize: 12.5,
                  color: AppColors.textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: MinimalCard(
                      onTap: () => pickFromDevice(ImageSource.camera),
                      radius: 20,
                      softShadow: false,
                      backgroundColor: AppColors.surfaceMuted,
                      borderColor: AppColors.primary.withValues(alpha: 0.3),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.photo_camera_outlined,
                            size: 20,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Camera',
                            style: AppTheme.displayFont(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: MinimalCard(
                      onTap: () => pickFromDevice(ImageSource.gallery),
                      radius: 20,
                      softShadow: false,
                      backgroundColor: AppColors.surfaceFaint,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.photo_library_outlined,
                            size: 20,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Gallery',
                            style: AppTheme.displayFont(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'नमुना फोटो',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: options.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  mainAxisExtent: 98,
                ),
                itemBuilder: (context, index) {
                  final item = options[index];
                  return MinimalCard(
                    onTap: () => Navigator.of(sheetContext).pop(item),
                    radius: 20,
                    softShadow: false,
                    backgroundColor: AppColors.surfaceFaint,
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Icon(item.icon, size: 22, color: item.tintColor),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.titleMarathi,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              item.symptomTagMarathi,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Opens a zoomable modal preview for an attached crop photo.
Future<void> showCropPhotoPreview({
  required BuildContext context,
  required CropPhotoDraft photo,
  String? cropNameMarathi,
}) {
  final hasFile = photo.localPath != null;

  return showDialog<void>(
    context: context,
    builder: (context) {
      return Dialog(
        backgroundColor: AppColors.background,
        insetPadding: const EdgeInsets.all(20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.xl),
        ),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      cropNameMarathi == null
                          ? photo.titleMarathi
                          : '$cropNameMarathi • ${photo.titleMarathi}',
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: 'Close Preview',
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: Container(
                  height: 240,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: hasFile
                        ? null
                        : LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              photo.tintColor.withValues(alpha: 0.22),
                              AppColors.surfaceFaint,
                            ],
                          ),
                    color: hasFile ? AppColors.videoCanvas : null,
                  ),
                  child: InteractiveViewer(
                    minScale: 1,
                    maxScale: 3,
                    child: hasFile
                        ? buildLocalImageView(
                            path: photo.localPath!,
                            fit: BoxFit.contain,
                          )
                        : Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 86,
                                  height: 86,
                                  decoration: BoxDecoration(
                                    color: AppColors.background,
                                    shape: BoxShape.circle,
                                    border:
                                        Border.all(color: AppColors.border),
                                  ),
                                  child: Icon(
                                    photo.icon,
                                    size: 42,
                                    color: photo.tintColor,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                StatusPill(
                                  label: photo.symptomTagMarathi,
                                  backgroundColor: AppColors.background,
                                  textColor: AppColors.textPrimary,
                                ),
                              ],
                            ),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'झूम करण्यासाठी दोन बोटांनी मोठे करा.',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
