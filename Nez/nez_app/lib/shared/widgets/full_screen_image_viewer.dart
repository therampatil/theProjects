import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/nez_colors.dart';

/// Shows a full-screen image viewer with pinch-to-zoom and swipe-to-dismiss.
void showFullScreenImage(BuildContext context, String imageUrl) {
  Navigator.of(context).push(
    PageRouteBuilder(
      opaque: false,
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 280),
      reverseTransitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (_, animation, _) => FadeTransition(
        opacity: animation,
        child: _FullScreenImageViewer(imageUrl: imageUrl),
      ),
    ),
  );
}

class _FullScreenImageViewer extends StatefulWidget {
  const _FullScreenImageViewer({required this.imageUrl});
  final String imageUrl;

  @override
  State<_FullScreenImageViewer> createState() => _FullScreenImageViewerState();
}

class _FullScreenImageViewerState extends State<_FullScreenImageViewer>
    with SingleTickerProviderStateMixin {
  late final TransformationController _transformCtrl;
  late final AnimationController _dismissCtrl;

  double _dragY = 0;
  bool _isDragging = false;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);
    _transformCtrl = TransformationController();
    _dismissCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _transformCtrl.dispose();
    _dismissCtrl.dispose();
    super.dispose();
  }

  bool get _isZoomed =>
      _transformCtrl.value.getMaxScaleOnAxis() > 1.01;

  void _onVerticalDragUpdate(DragUpdateDetails details) {
    if (_isZoomed) return;
    setState(() {
      _isDragging = true;
      _dragY += details.delta.dy;
    });
  }

  void _onVerticalDragEnd(DragEndDetails details) {
    if (_isZoomed) return;
    final velocity = details.primaryVelocity ?? 0;
    if (_dragY.abs() > 120 || velocity.abs() > 700) {
      _dismiss();
    } else {
      setState(() {
        _isDragging = false;
        _dragY = 0;
      });
    }
  }

  void _dismiss() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    Navigator.of(context).pop();
  }

  double get _bgOpacity {
    final drag = _dragY.abs();
    return (1 - (drag / 400)).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AnimatedContainer(
        duration: _isDragging ? Duration.zero : const Duration(milliseconds: 220),
        color: Colors.black.withValues(alpha: _bgOpacity * 0.92),
        child: Stack(
          children: [
            // ── Dismissible image area ──────────────────────────────────────
            GestureDetector(
              onVerticalDragUpdate: _onVerticalDragUpdate,
              onVerticalDragEnd: _onVerticalDragEnd,
              onTap: _dismiss,
              child: Center(
                child: AnimatedContainer(
                  duration: _isDragging ? Duration.zero : const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                  transform: Matrix4.translationValues(0, _dragY, 0),
                  child: InteractiveViewer(
                    transformationController: _transformCtrl,
                    minScale: 0.8,
                    maxScale: 5.0,
                    onInteractionEnd: (_) => setState(() {}),
                    child: Hero(
                      tag: widget.imageUrl,
                      child: Image.network(
                        widget.imageUrl,
                        fit: BoxFit.contain,
                        width: MediaQuery.of(context).size.width,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return SizedBox(
                            height: 200,
                            child: Center(
                              child: CircularProgressIndicator(
                                value: loadingProgress.expectedTotalBytes != null
                                    ? loadingProgress.cumulativeBytesLoaded /
                                        loadingProgress.expectedTotalBytes!
                                    : null,
                                color: context.colors.yellow,
                                strokeWidth: 2,
                              ),
                            ),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) => Icon(
                          Icons.broken_image_rounded,
                          color: Colors.white54,
                          size: 64,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // ── Close button ────────────────────────────────────────────────
            Positioned(
              top: MediaQuery.of(context).padding.top + 16,
              right: 20,
              child: GestureDetector(
                onTap: _dismiss,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.5),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white24, width: 1),
                  ),
                  child: Icon(Icons.close_rounded, color: Colors.white, size: 20),
                ),
              ),
            ),

            // ── Hint label (fade after first gesture) ───────────────────────
            if (!_isDragging && _dragY == 0)
              Positioned(
                bottom: MediaQuery.of(context).padding.bottom + 24,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Pinch to zoom · Swipe to close',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
