import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class MapViewScreen extends StatelessWidget {
  const MapViewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Dark map background
          Container(decoration: const BoxDecoration(gradient: AppColors.darkGradient)),
          // Grid for map feel
          CustomPaint(size: MediaQuery.of(context).size, painter: _MapGridPainter()),

          // Mock map pins
          ..._buildPins(),

          // Top bar
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 44, height: 44,
                    decoration: AppDecorations.glassmorphism(opacity: 0.15, borderRadius: 14),
                    child: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 22),
                  ),
                ),
                const Expanded(
                  child: Text("Bản Đồ Ẩm Thực", textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                ),
                Container(
                  width: 44, height: 44,
                  decoration: AppDecorations.glassmorphism(opacity: 0.15, borderRadius: 14),
                  child: const Icon(Icons.my_location_rounded, color: Colors.white, size: 22),
                ),
              ]),
            ),
          ),

          // Bottom info card
          Positioned(
            left: 20, right: 20, bottom: 30,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 20, offset: const Offset(0, 8))],
              ),
              child: Row(children: [
                Container(
                  width: 56, height: 56,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [AppColors.deepRed, Color(0xFF880E4F)]),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.ramen_dining, color: Colors.white, size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text("Phở Hòa Pasteur", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                    const SizedBox(height: 4),
                    Row(children: [
                      const Icon(Icons.star_rounded, color: AppColors.gold, size: 16),
                      const SizedBox(width: 3),
                      const Text("4.8", style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                      const SizedBox(width: 10),
                      Icon(Icons.near_me_rounded, color: AppColors.deepRed.withValues(alpha: 0.6), size: 14),
                      const SizedBox(width: 3),
                      const Text("200m", style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                    ]),
                  ]),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [AppColors.gold, AppColors.amber]),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text("Đi ngay", style: TextStyle(color: Color(0xFF4A148C), fontWeight: FontWeight.w700, fontSize: 13)),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildPins() {
    final pins = [
      {'top': 200.0, 'left': 80.0, 'label': 'Phở', 'active': true},
      {'top': 280.0, 'left': 220.0, 'label': 'Bánh mì', 'active': false},
      {'top': 350.0, 'left': 140.0, 'label': 'Bún bò', 'active': false},
      {'top': 180.0, 'left': 280.0, 'label': 'Cà phê', 'active': false},
      {'top': 420.0, 'left': 100.0, 'label': 'Cơm tấm', 'active': false},
    ];
    return pins.map((p) {
      final active = p['active'] as bool;
      return Positioned(
        top: p['top'] as double, left: p['left'] as double,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: active ? AppColors.gold : Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(p['label'] as String, style: TextStyle(color: active ? const Color(0xFF4A148C) : Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
          ),
          const SizedBox(height: 4),
          Container(
            width: active ? 16 : 12, height: active ? 16 : 12,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: active ? AppColors.gold : AppColors.deepRed,
              boxShadow: active ? [BoxShadow(color: AppColors.gold.withValues(alpha: 0.5), blurRadius: 10, spreadRadius: 3)] : [],
              border: Border.all(color: Colors.white, width: 2),
            ),
          ),
        ]),
      );
    }).toList();
  }
}

class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.03)..strokeWidth = 0.5;
    for (double x = 0; x < size.width; x += 50) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += 50) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
    // Draw some "roads"
    final roadPaint = Paint()..color = Colors.white.withValues(alpha: 0.06)..strokeWidth = 2;
    canvas.drawLine(Offset(0, size.height * 0.4), Offset(size.width, size.height * 0.35), roadPaint);
    canvas.drawLine(Offset(size.width * 0.3, 0), Offset(size.width * 0.35, size.height), roadPaint);
    canvas.drawLine(Offset(0, size.height * 0.7), Offset(size.width, size.height * 0.65), roadPaint);
    canvas.drawLine(Offset(size.width * 0.7, 0), Offset(size.width * 0.65, size.height), roadPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}