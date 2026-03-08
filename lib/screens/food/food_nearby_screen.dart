import 'package:flutter/material.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_theme.dart';

class FoodNearbyScreen extends StatelessWidget {
  const FoodNearbyScreen({super.key});

  static const _restaurants = [
    {'name': 'Phở Hòa Pasteur', 'cuisine': 'Phở truyền thống', 'rating': '4.8', 'distance': '200m', 'price': '₫₫', 'icon': Icons.ramen_dining, 'color': Color(0xFFE53935)},
    {'name': 'Bánh Mì Huỳnh Hoa', 'cuisine': 'Bánh mì Sài Gòn', 'rating': '4.9', 'distance': '350m', 'price': '₫', 'icon': Icons.bakery_dining, 'color': Color(0xFFFF8F00)},
    {'name': 'Bún Bò Nam Bộ', 'cuisine': 'Bún & Hủ tiếu', 'rating': '4.6', 'distance': '500m', 'price': '₫₫', 'icon': Icons.soup_kitchen, 'color': Color(0xFF43A047)},
    {'name': 'Cà Phê Trung Nguyên', 'cuisine': 'Cà phê & Đồ uống', 'rating': '4.7', 'distance': '180m', 'price': '₫₫', 'icon': Icons.local_cafe, 'color': Color(0xFF6D4C41)},
    {'name': 'Cơm Tấm Bụi SG', 'cuisine': 'Cơm tấm', 'rating': '4.5', 'distance': '600m', 'price': '₫', 'icon': Icons.rice_bowl, 'color': Color(0xFFF57C00)},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 140, floating: false, pinned: true,
            backgroundColor: AppColors.deepRed,
            leading: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.arrow_back_rounded, color: Colors.white),
              ),
            ),
            actions: [
              GestureDetector(
                onTap: () => Navigator.pushNamed(context, AppRoutes.map),
                child: Container(
                  margin: const EdgeInsets.all(8), width: 42,
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.map_rounded, color: Colors.white),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              title: const Text("Ẩm Thực Gần Đây", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: Colors.white)),
              background: Container(
                decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFC62828), Color(0xFF880E4F)])),
                child: Align(alignment: Alignment.centerRight, child: Padding(padding: const EdgeInsets.only(right: 10), child: Icon(Icons.restaurant_rounded, size: 100, color: Colors.white.withValues(alpha: 0.08)))),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10, offset: const Offset(0, 4))]),
                child: Row(children: [
                  const Icon(Icons.search_rounded, color: AppColors.textSecondary),
                  const SizedBox(width: 12),
                  Expanded(child: TextField(decoration: InputDecoration(hintText: "Tìm kiếm món ăn...", hintStyle: TextStyle(color: AppColors.textSecondary), border: InputBorder.none))),
                  Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: AppColors.deepRed.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.tune_rounded, color: AppColors.deepRed, size: 20)),
                ]),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 50,
              child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 20), children: [
                _buildChip("🍜 Tất cả", true), _buildChip("🍲 Phở", false), _buildChip("🥖 Bánh mì", false), _buildChip("☕ Cà phê", false),
              ]),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 8)),
          SliverList(delegate: SliverChildBuilderDelegate((context, index) => _buildCard(_restaurants[index]), childCount: _restaurants.length)),
          const SliverToBoxAdapter(child: SizedBox(height: 20)),
        ],
      ),
    );
  }

  Widget _buildChip(String label, bool active) {
    return Container(
      margin: const EdgeInsets.only(right: 10),
      child: Chip(
        label: Text(label, style: TextStyle(color: active ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 13)),
        backgroundColor: active ? AppColors.deepRed : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: active ? AppColors.deepRed : Colors.grey.withValues(alpha: 0.2))),
        padding: const EdgeInsets.symmetric(horizontal: 4),
      ),
    );
  }

  Widget _buildCard(Map<String, dynamic> r) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      decoration: AppDecorations.premiumCard(),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(children: [
          Container(
            width: 64, height: 64,
            decoration: BoxDecoration(color: (r['color'] as Color).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(16)),
            child: Icon(r['icon'] as IconData, color: r['color'] as Color, size: 30),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(r['name'] as String, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              const SizedBox(height: 4),
              Text(r['cuisine'] as String, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              const SizedBox(height: 8),
              Row(children: [
                const Icon(Icons.star_rounded, color: AppColors.gold, size: 16), const SizedBox(width: 3),
                Text(r['rating'] as String, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                const SizedBox(width: 12),
                Icon(Icons.near_me_rounded, color: AppColors.deepRed.withValues(alpha: 0.6), size: 14), const SizedBox(width: 3),
                Text(r['distance'] as String, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                const SizedBox(width: 12),
                Text(r['price'] as String, style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.w700, fontSize: 13)),
              ]),
            ]),
          ),
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(color: AppColors.cream, borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.textSecondary),
          ),
        ]),
      ),
    );
  }
}