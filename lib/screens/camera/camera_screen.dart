import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import '../../theme/app_theme.dart';
import '../../main.dart';
import 'landmark_sheet.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  CameraController? _cameraController;
  bool _isCameraInitialized = false;
  bool _isFrontCamera = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _initCamera();
  }

  Future<void> _initCamera() async {
    if (cameras.isEmpty) return;
    
    final cameraDirection = _isFrontCamera 
        ? CameraLensDirection.front 
        : CameraLensDirection.back;

    // Lọc tìm camera theo hướng mong muốn
    CameraDescription selectedCamera;
    try {
      selectedCamera = cameras.firstWhere(
        (doc) => doc.lensDirection == cameraDirection,
      );
    } catch (e) {
      // Nếu không tìm thấy, lấy thư viện mặc định
      selectedCamera = cameras.first;
    }

    // Huỷ camera controller cũ trước khi khởi tạo lại (nếu có)
    if (_cameraController != null) {
      final oldController = _cameraController;
      _cameraController = null;
      await oldController?.dispose();
    }

    _cameraController = CameraController(
      selectedCamera,
      ResolutionPreset.max,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );

    try {
      await _cameraController!.initialize();
      if (mounted) {
        setState(() {
          _isCameraInitialized = true;
        });
      }
    } catch (e) {
      debugPrint("Camera initialize error: $e");
    }
  }

  Future<void> _toggleCamera() async {
    if (cameras.length < 2) return; // Không có gì để chuyển
    
    setState(() {
      _isCameraInitialized = false; // Tạm tắt UI hiển thị camera cũ
      _isFrontCamera = !_isFrontCamera;
    });
    
    await _initCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pulseController.dispose();
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }
    if (state == AppLifecycleState.inactive) {
      _cameraController?.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initCamera();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Camera Background
          if (_isCameraInitialized && _cameraController != null)
            SizedBox.expand(
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: _cameraController!.value.previewSize?.height ?? MediaQuery.of(context).size.width,
                  height: _cameraController!.value.previewSize?.width ?? MediaQuery.of(context).size.height,
                  child: CameraPreview(_cameraController!),
                ),
              ),
            )
          else
            Container(decoration: const BoxDecoration(gradient: AppColors.darkGradient)),

          // Grid overlay
          CustomPaint(
            size: MediaQuery.of(context).size,
            painter: _GridPainter(),
          ),

          // Top bar
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildTopButton(Icons.arrow_back_rounded, () {
                    Navigator.pop(context);
                  }),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: AppDecorations.glassmorphism(
                      opacity: 0.15,
                      borderRadius: 20,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xFF4CAF50),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          "AI Scanning",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildTopButton(Icons.flip_camera_ios_rounded, () {
                    _toggleCamera();
                  }),
                ],
              ),
            ),
          ),

          // AR Scan frame
          Center(
            child: AnimatedBuilder(
              animation: _pulseAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: _pulseAnimation.value,
                  child: SizedBox(
                    width: 260,
                    height: 260,
                    child: CustomPaint(
                      painter: _ScanFramePainter(),
                    ),
                  ),
                );
              },
            ),
          ),


          // Floating landmark label
          Positioned(
            top: MediaQuery.of(context).size.height * 0.25 - 30,
            left: 40,
            right: 40,
            child: Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: AppDecorations.glassmorphism(
                  color: AppColors.gold,
                  opacity: 0.2,
                  borderRadius: 16,
                  borderOpacity: 0.3,
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.location_on, color: AppColors.gold, size: 20),
                    SizedBox(width: 8),
                    Text(
                      "Nhà Thờ Đức Bà",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Capture button
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 50),
              child: GestureDetector(
                onTap: () async {
                  if (_cameraController != null && _cameraController!.value.isInitialized) {
                    try {
                      // Chụp lại ảnh từ camera thay vì pausePreview
                      final XFile file = await _cameraController!.takePicture();
                      
                      if (context.mounted) {
                        // Hiện Bottom Sheet và truyền ảnh vừa chụp vào nếu cần
                        // Hoặc đơn giản là hiển thị sheet (sheet sẽ che một phần camera)
                        await showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (_) => LandmarkSheet(imagePath: file.path),
                        );
                      }
                    } catch (e) {
                      debugPrint('Error handling capture: $e');
                    }
                  }
                },
                child: AnimatedBuilder(
                  animation: _pulseAnimation,
                  builder: (context, child) {
                    return Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [AppColors.gold, AppColors.amber],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.gold
                                .withValues(alpha: 0.3 + 0.3 * _pulseAnimation.value),
                            blurRadius: 20 + 10 * _pulseAnimation.value,
                            spreadRadius: 2 + 4 * _pulseAnimation.value,
                          ),
                        ],
                      ),
                      child: Container(
                        margin: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border:
                              Border.all(color: Colors.white, width: 3),
                        ),
                        child: const Icon(
                          Icons.camera_alt_rounded,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: AppDecorations.glassmorphism(
          opacity: 0.15,
          borderRadius: 14,
        ),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.04)
      ..strokeWidth = 0.5;

    const spacing = 40.0;
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ScanFramePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.gold
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    const cornerLen = 40.0;
    const r = 12.0;

    // Top-left
    canvas.drawLine(
        const Offset(0, cornerLen), const Offset(0, r), paint);
    canvas.drawArc(
        const Rect.fromLTWH(0, 0, r * 2, r * 2), 3.14, 1.57, false, paint);
    canvas.drawLine(const Offset(r, 0), Offset(cornerLen, 0), paint);

    // Top-right
    canvas.drawLine(
        Offset(size.width - cornerLen, 0), Offset(size.width - r, 0), paint);
    canvas.drawArc(Rect.fromLTWH(size.width - r * 2, 0, r * 2, r * 2),
        -1.57, 1.57, false, paint);
    canvas.drawLine(Offset(size.width, r),
        Offset(size.width, cornerLen), paint);

    // Bottom-left
    canvas.drawLine(const Offset(0, 0).translate(0, size.height - cornerLen),
        Offset(0, size.height - r), paint);
    canvas.drawArc(
        Rect.fromLTWH(0, size.height - r * 2, r * 2, r * 2),
        1.57,
        1.57,
        false,
        paint);
    canvas.drawLine(
        Offset(r, size.height), Offset(cornerLen, size.height), paint);

    // Bottom-right
    canvas.drawLine(Offset(size.width - cornerLen, size.height),
        Offset(size.width - r, size.height), paint);
    canvas.drawArc(
        Rect.fromLTWH(
            size.width - r * 2, size.height - r * 2, r * 2, r * 2),
        0,
        1.57,
        false,
        paint);
    canvas.drawLine(Offset(size.width, size.height - r),
        Offset(size.width, size.height - cornerLen), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}