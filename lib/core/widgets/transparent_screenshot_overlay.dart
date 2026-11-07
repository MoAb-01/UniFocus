import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import '../utils/screenshot_saver/screenshot_saver.dart';

class TransparentScreenshotOverlay extends StatefulWidget {
  final Widget child;

  const TransparentScreenshotOverlay({
    super.key,
    required this.child,
  });

  @override
  State<TransparentScreenshotOverlay> createState() =>
      _TransparentScreenshotOverlayState();
}

class _TransparentScreenshotOverlayState
    extends State<TransparentScreenshotOverlay> {
  final GlobalKey _screenKey = GlobalKey();
  final GlobalKey _frameKey = GlobalKey();

  bool _isCapturing = false;
  bool _renderWithFrame = false;
  String? _toastMessage;

  // Floating button position (default: bottom right, above bottom nav bar)
  Offset _buttonOffset = const Offset(20, 100);
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    // Register keyboard shortcut listener
    ServicesBinding.instance.keyboard.addHandler(_onKey);
  }

  @override
  void dispose() {
    ServicesBinding.instance.keyboard.removeHandler(_onKey);
    super.dispose();
  }

  bool _onKey(KeyEvent event) {
    if (event is KeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.f8) {
        _takeScreenshot(withFrame: false);
        return true;
      } else if (event.logicalKey == LogicalKeyboardKey.f9) {
        _takeScreenshot(withFrame: true);
        return true;
      }
    }
    return false;
  }

  Future<void> _takeScreenshot({required bool withFrame}) async {
    if (_isCapturing) return;

    setState(() {
      _isCapturing = true;
      _renderWithFrame = withFrame;
    });

    // Wait for the overlay to disappear and the target frame to paint
    await WidgetsBinding.instance.endOfFrame;
    await Future.delayed(const Duration(milliseconds: 60));

    try {
      final targetKey = withFrame ? _frameKey : _screenKey;
      final boundary =
          targetKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;

      if (boundary == null) {
        _showToast('Capture error: Render boundary not ready');
        return;
      }

      // Render at 3x retina pixel ratio for crisp, high-definition captures
      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final ByteData? byteData =
          await image.toByteData(format: ui.ImageByteFormat.png);

      if (byteData == null) {
        _showToast('Capture error: Failed to encode PNG');
        return;
      }

      final Uint8List pngBytes = byteData.buffer.asUint8List();
      final now = DateTime.now();
      final timestamp =
          '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}_'
          '${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}${now.second.toString().padLeft(2, '0')}';
      final fileName = withFrame
          ? 'unifocus_mockup_$timestamp.png'
          : 'unifocus_screen_$timestamp.png';

      final success =
          await ScreenshotSaver.savePng(pngBytes, fileName: fileName);
      if (success) {
        _showToast('📸 Transparent PNG downloaded! ($fileName)');
      } else {
        _showToast('Error saving screenshot file');
      }
    } catch (e) {
      _showToast('Screenshot error: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isCapturing = false;
          _renderWithFrame = false;
        });
      }
    }
  }

  void _showToast(String message) {
    if (!mounted) return;
    setState(() => _toastMessage = message);
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted && _toastMessage == message) {
        setState(() => _toastMessage = null);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb) {
      return widget.child;
    }

    final mediaQuery = MediaQuery.of(context);
    final screenSize = mediaQuery.size;

    return Stack(
      children: [
        // Target 1: Pure Screen (wrapped in RepaintBoundary with transparent rounded corners)
        if (!_renderWithFrame)
          RepaintBoundary(
            key: _screenKey,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(40),
              child: widget.child,
            ),
          )
        else
          // Target 2: High-definition Phone Mockup with Transparent Outer Canvas
          RepaintBoundary(
            key: _frameKey,
            child: Container(
              color: Colors.transparent, // Completely transparent outside phone
              padding: const EdgeInsets.all(24),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E22), // Titanium phone bezel
                  borderRadius: BorderRadius.circular(48),
                  border: Border.all(
                    color: const Color(0xFF383842),
                    width: 2.0,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x77000000),
                      offset: Offset(0, 16),
                      blurRadius: 36,
                      spreadRadius: -4,
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(10),
                child: Stack(
                  alignment: Alignment.topCenter,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(38),
                      child: widget.child,
                    ),
                    // Front camera punch hole
                    Positioned(
                      top: 10,
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: const Color(0xFF0A0A0C),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFF2C2C30),
                            width: 1.0,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

        // Toast Banner
        if (_toastMessage != null)
          Positioned(
            top: 24,
            left: 20,
            right: 20,
            child: Center(
              child: Material(
                color: Colors.transparent,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF163C24),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x66000000),
                        offset: Offset(0, 4),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.check_circle_outline_rounded,
                          color: Colors.white, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        _toastMessage!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Plus Jakarta Sans',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

        // Floating Movable Camera Controls (Hidden while capturing)
        if (!_isCapturing)
          Positioned(
            right: _buttonOffset.dx,
            bottom: _buttonOffset.dy,
            child: GestureDetector(
              onPanUpdate: (details) {
                setState(() {
                  _buttonOffset = Offset(
                    (_buttonOffset.dx - details.delta.dx)
                        .clamp(10.0, screenSize.width - 80),
                    (_buttonOffset.dy - details.delta.dy)
                        .clamp(10.0, screenSize.height - 80),
                  );
                });
              },
              child: Material(
                color: Colors.transparent,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    color: const Color(0xFF211A17),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: const Color(0xFFFAF7F2).withValues(alpha: 0.2),
                      width: 1.5,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x55000000),
                        offset: Offset(0, 5),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Camera trigger / expand button
                      InkWell(
                        onTap: () {
                          setState(() => _isExpanded = !_isExpanded);
                        },
                        borderRadius: BorderRadius.circular(28),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.camera_alt_rounded,
                                color: Color(0xFFC2EDCA),
                                size: 19,
                              ),
                              const SizedBox(width: 6),
                              const Text(
                                'PNG',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.8,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                _isExpanded
                                    ? Icons.chevron_left_rounded
                                    : Icons.chevron_right_rounded,
                                color: Colors.white60,
                                size: 16,
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Expanded Action Buttons
                      if (_isExpanded) ...[
                        Container(
                          width: 1,
                          height: 20,
                          color: Colors.white24,
                        ),
                        // Screen only button
                        InkWell(
                          onTap: () => _takeScreenshot(withFrame: false),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: 10, vertical: 10),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.crop_portrait_rounded,
                                    color: Colors.white, size: 15),
                                SizedBox(width: 4),
                                Text(
                                  'Screen',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 20,
                          color: Colors.white24,
                        ),
                        // Mockup with frame button
                        InkWell(
                          onTap: () => _takeScreenshot(withFrame: true),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: 10, vertical: 10),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.phone_android_rounded,
                                    color: Color(0xFFFC934F), size: 15),
                                SizedBox(width: 4),
                                Text(
                                  'Mockup',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
