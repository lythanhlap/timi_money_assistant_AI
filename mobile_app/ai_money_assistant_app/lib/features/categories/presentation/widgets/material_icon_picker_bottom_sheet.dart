import 'package:flutter/material.dart';

import '../../../../core/utils/icon_color_helper.dart';

class MaterialIconOption {
  final String keyName;
  final String label;
  final IconData icon;

  const MaterialIconOption({
    required this.keyName,
    required this.label,
    required this.icon,
  });
}

class MaterialIconPickerBottomSheet extends StatefulWidget {
  const MaterialIconPickerBottomSheet({
    super.key,
    this.initialSelectedKey,
  });

  final String? initialSelectedKey;

  static Future<String?> show(
      BuildContext context, {
        String? initialSelectedKey,
      }) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => MaterialIconPickerBottomSheet(
        initialSelectedKey: initialSelectedKey,
      ),
    );
  }

  @override
  State<MaterialIconPickerBottomSheet> createState() =>
      _MaterialIconPickerBottomSheetState();
}

class _MaterialIconPickerBottomSheetState
    extends State<MaterialIconPickerBottomSheet> {
  final TextEditingController _searchController = TextEditingController();

  late final List<MaterialIconOption> _allIcons;
  String _keyword = '';

  @override
  void initState() {
    super.initState();

    _allIcons = const [
      // --- ĂN UỐNG ---
      MaterialIconOption(keyName: 'restaurant', label: 'Nhà hàng', icon: Icons.restaurant),
      MaterialIconOption(keyName: 'fastfood', label: 'Ăn nhanh', icon: Icons.fastfood),
      MaterialIconOption(keyName: 'local_pizza', label: 'Pizza', icon: Icons.local_pizza),
      MaterialIconOption(keyName: 'bakery_dining', label: 'Bánh mì', icon: Icons.bakery_dining),
      MaterialIconOption(keyName: 'cake', label: 'Bánh ngọt', icon: Icons.cake),
      MaterialIconOption(keyName: 'icecream', label: 'Kem', icon: Icons.icecream),
      MaterialIconOption(keyName: 'coffee', label: 'Cà phê', icon: Icons.coffee),
      MaterialIconOption(keyName: 'liquor', label: 'Rượu bia', icon: Icons.liquor),
      MaterialIconOption(keyName: 'lunch_dining', label: 'Ăn trưa', icon: Icons.lunch_dining),

      // --- MUA SẮM ---
      MaterialIconOption(keyName: 'local_grocery_store', label: 'Siêu thị', icon: Icons.local_grocery_store),
      MaterialIconOption(keyName: 'shopping_cart', label: 'Mua sắm', icon: Icons.shopping_cart),
      MaterialIconOption(keyName: 'shopping_bag', label: 'Túi quà', icon: Icons.shopping_bag),
      MaterialIconOption(keyName: 'sell', label: 'Giảm giá', icon: Icons.sell),
      MaterialIconOption(keyName: 'credit_card', label: 'Thẻ tín dụng', icon: Icons.credit_card),

      // --- DI CHUYỂN ---
      MaterialIconOption(keyName: 'directions_car', label: 'Ô tô', icon: Icons.directions_car),
      MaterialIconOption(keyName: 'two_wheeler', label: 'Xe máy', icon: Icons.two_wheeler),
      MaterialIconOption(keyName: 'directions_bike', label: 'Xe đạp', icon: Icons.directions_bike),
      MaterialIconOption(keyName: 'directions_bus', label: 'Xe buýt', icon: Icons.directions_bus),
      MaterialIconOption(keyName: 'train', label: 'Tàu hỏa', icon: Icons.train),
      MaterialIconOption(keyName: 'flight', label: 'Máy bay', icon: Icons.flight),
      MaterialIconOption(keyName: 'directions_boat', label: 'Tàu thủy', icon: Icons.directions_boat),
      MaterialIconOption(keyName: 'emoji_transportation', label: 'Vận tải', icon: Icons.emoji_transportation),
      MaterialIconOption(keyName: 'delivery_dining', label: 'Giao hàng', icon: Icons.delivery_dining),

      // --- NHÀ CỬA & TIỆN ÍCH ---
      MaterialIconOption(keyName: 'home', label: 'Nhà ở', icon: Icons.home),
      MaterialIconOption(keyName: 'electric_bolt', label: 'Tiền điện', icon: Icons.electric_bolt),
      MaterialIconOption(keyName: 'water_drop', label: 'Tiền nước', icon: Icons.water_drop),
      MaterialIconOption(keyName: 'wifi', label: 'Internet', icon: Icons.wifi),
      MaterialIconOption(keyName: 'lightbulb', label: 'Điện năng', icon: Icons.lightbulb),
      MaterialIconOption(keyName: 'chair', label: 'Nội thất', icon: Icons.chair),
      MaterialIconOption(keyName: 'iron', label: 'Giặt là', icon: Icons.iron),
      MaterialIconOption(keyName: 'build', label: 'Sửa chữa', icon: Icons.build),

      // --- SỨC KHỎE & THỂ THAO ---
      MaterialIconOption(keyName: 'medical_services', label: 'Y tế', icon: Icons.medical_services),
      MaterialIconOption(keyName: 'local_pharmacy', label: 'Thuốc', icon: Icons.local_pharmacy),
      MaterialIconOption(keyName: 'fitness_center', label: 'Gym', icon: Icons.fitness_center),
      MaterialIconOption(keyName: 'sports_soccer', label: 'Bóng đá', icon: Icons.sports_soccer),
      MaterialIconOption(keyName: 'sports_basketball', label: 'Bóng rổ', icon: Icons.sports_basketball),
      MaterialIconOption(keyName: 'pool', label: 'Bơi lội', icon: Icons.pool),
      MaterialIconOption(keyName: 'directions_run', label: 'Chạy bộ', icon: Icons.directions_run),
      MaterialIconOption(keyName: 'spa', label: 'Làm đẹp/Spa', icon: Icons.spa),

      // --- GIẢI TRÍ & DU LỊCH ---
      MaterialIconOption(keyName: 'movie', label: 'Phim ảnh', icon: Icons.movie),
      MaterialIconOption(keyName: 'sports_esports', label: 'Trò chơi', icon: Icons.sports_esports),
      MaterialIconOption(keyName: 'music_note', label: 'Âm nhạc', icon: Icons.music_note),
      MaterialIconOption(keyName: 'theater_comedy', label: 'Sân khấu', icon: Icons.theater_comedy),
      MaterialIconOption(keyName: 'camera_alt', label: 'Chụp ảnh', icon: Icons.camera_alt),
      MaterialIconOption(keyName: 'beach_access', label: 'Du lịch', icon: Icons.beach_access),
      MaterialIconOption(keyName: 'park', label: 'Công viên', icon: Icons.park),
      MaterialIconOption(keyName: 'forest', label: 'Rừng núi', icon: Icons.forest),

      // --- TÀI CHÍNH ---
      MaterialIconOption(keyName: 'payments', label: 'Thanh toán', icon: Icons.payments),
      MaterialIconOption(keyName: 'savings', label: 'Tiết kiệm', icon: Icons.savings),
      MaterialIconOption(keyName: 'currency_exchange', label: 'Ngoại tệ', icon: Icons.currency_exchange),
      MaterialIconOption(keyName: 'insights', label: 'Đầu tư', icon: Icons.insights),
      MaterialIconOption(keyName: 'account_balance', label: 'Ngân hàng', icon: Icons.account_balance),
      MaterialIconOption(keyName: 'wallet', label: 'Ví tiền', icon: Icons.wallet),

      // --- HỌC TẬP & CÔNG VIỆC ---
      MaterialIconOption(keyName: 'school', label: 'Trường học', icon: Icons.school),
      MaterialIconOption(keyName: 'book', label: 'Sách', icon: Icons.book),
      MaterialIconOption(keyName: 'work', label: 'Công việc', icon: Icons.work),
      MaterialIconOption(keyName: 'laptop_mac', label: 'Máy tính', icon: Icons.laptop_mac),
      MaterialIconOption(keyName: 'phone_android', label: 'Điện thoại', icon: Icons.phone_android),

      // --- ĐỒ UỐNG ---
      MaterialIconOption(keyName: 'local_cafe', label: 'Cà phê', icon: Icons.local_cafe),
      MaterialIconOption(keyName: 'coffee', label: 'Cà phê nóng', icon: Icons.coffee),
      MaterialIconOption(keyName: 'local_drink', label: 'Nước lọc', icon: Icons.local_drink),
      MaterialIconOption(keyName: 'liquor', label: 'Rượu mạnh', icon: Icons.liquor),
      MaterialIconOption(keyName: 'wine_bar', label: 'Rượu vang', icon: Icons.wine_bar),
      MaterialIconOption(keyName: 'local_bar', label: 'Cocktail', icon: Icons.local_bar),
      MaterialIconOption(keyName: 'sports_bar', label: 'Bia', icon: Icons.sports_bar),
      MaterialIconOption(keyName: 'tea', label: 'Trà/Trà sữa', icon: Icons.emoji_food_beverage),
      MaterialIconOption(keyName: 'water_drop', label: 'Nước đóng chai', icon: Icons.water_drop),
      MaterialIconOption(keyName: 'milk', label: 'Sữa', icon: Icons.breakfast_dining), // Hoặc Icons.breakfast_dining tùy bản Flutter
      MaterialIconOption(keyName: 'drink', label: 'Đồ uống', icon: Icons.liquor),

      // --- KHÁC ---
      MaterialIconOption(keyName: 'pets', label: 'Thú cưng', icon: Icons.pets),
      MaterialIconOption(keyName: 'volunteer_activism', label: 'Từ thiện', icon: Icons.volunteer_activism),
      MaterialIconOption(keyName: 'category', label: 'Khác', icon: Icons.category),

      // --- GIA ĐÌNH & CON CÁI ---
      MaterialIconOption(keyName: 'baby_changing_station', label: 'Em bé', icon: Icons.baby_changing_station),
      MaterialIconOption(keyName: 'crib', label: 'Nôi em bé', icon: Icons.crib),
      MaterialIconOption(keyName: 'stroller', label: 'Xe đẩy', icon: Icons.stroller),
      MaterialIconOption(keyName: 'toy', label: 'Đồ chơi', icon: Icons.toys),
      MaterialIconOption(keyName: 'elderly', label: 'Người cao tuổi', icon: Icons.elderly),

      // --- SỨC KHỎE CHI TIẾT ---
      MaterialIconOption(keyName: 'vaccines', label: 'Tiêm chủng', icon: Icons.vaccines),
      MaterialIconOption(keyName: 'monitor_heart', label: 'Nhịp tim', icon: Icons.monitor_heart),
      MaterialIconOption(keyName: 'bloodtype', label: 'Xét nghiệm', icon: Icons.bloodtype),

      // --- NHÀ CỬA & TIỆN ÍCH ---
      MaterialIconOption(keyName: 'garage', label: 'Gara', icon: Icons.garage),
      MaterialIconOption(keyName: 'roofing', label: 'Mái nhà', icon: Icons.roofing),
      MaterialIconOption(keyName: 'yard', label: 'Sân vườn', icon: Icons.yard),
      MaterialIconOption(keyName: 'cleaning_services', label: 'Dọn dẹp', icon: Icons.cleaning_services),
      MaterialIconOption(keyName: 'plumbing', label: 'Sửa ống nước', icon: Icons.plumbing),
      MaterialIconOption(keyName: 'electrical_services', label: 'Điện lạnh', icon: Icons.electrical_services),

      // --- THÚ CƯNG CHI TIẾT ---
      MaterialIconOption(keyName: 'dog', label: 'Chó', icon: Icons.pets), // Icons không có dog riêng
      MaterialIconOption(keyName: 'cat', label: 'Mèo', icon: Icons.pets),
      MaterialIconOption(keyName: 'pet_supplies', label: 'Đồ thú cưng', icon: Icons.pets),

      // --- DU LỊCH & NGOÀI TRỜI ---
      MaterialIconOption(keyName: 'backpack', label: 'Ba lô', icon: Icons.backpack),
      MaterialIconOption(keyName: 'lugar', label: 'Địa điểm', icon: Icons.luggage),
      MaterialIconOption(keyName: 'tour', label: 'Tour du lịch', icon: Icons.tour),
      MaterialIconOption(keyName: 'compass', label: 'La bàn', icon: Icons.compass_calibration),
      MaterialIconOption(keyName: 'sailing', label: 'Thuyền buồm', icon: Icons.sailing),

      // --- THỜI TRANG ---
      MaterialIconOption(keyName: 'dress', label: 'Váy', icon: Icons.checkroom),
      MaterialIconOption(keyName: 'watch', label: 'Đồng hồ', icon: Icons.watch),
      MaterialIconOption(keyName: 'backpack', label: 'Ba lô', icon: Icons.backpack),

      // --- CÔNG NGHỆ ---
      MaterialIconOption(keyName: 'tablet', label: 'Máy tính bảng', icon: Icons.tablet),
      MaterialIconOption(keyName: 'headphones', label: 'Tai nghe', icon: Icons.headphones),
      MaterialIconOption(keyName: 'speaker', label: 'Loa', icon: Icons.speaker),
      MaterialIconOption(keyName: 'memory', label: 'Ổ cứng', icon: Icons.memory),
      MaterialIconOption(keyName: 'security', label: 'Bảo mật', icon: Icons.security),

      // --- SỰ KIỆN ---
      MaterialIconOption(keyName: 'wedding', label: 'Đám cưới', icon: Icons.celebration),
      MaterialIconOption(keyName: 'birthday', label: 'Sinh nhật', icon: Icons.cake),
      MaterialIconOption(keyName: 'festival', label: 'Lễ hội', icon: Icons.festival),
      MaterialIconOption(keyName: 'confirmation_number', label: 'Vé sự kiện', icon: Icons.confirmation_number),

      // --- THỂ THAO CHI TIẾT ---
      MaterialIconOption(keyName: 'golf_course', label: 'Golf', icon: Icons.golf_course),
      MaterialIconOption(keyName: 'table_restaurant', label: 'Bida', icon: Icons.table_restaurant),
      MaterialIconOption(keyName: 'bowling', label: 'Bowling', icon: Icons.sports_tennis), // gần nhất
      MaterialIconOption(keyName: 'skateboarding', label: 'Trượt ván', icon: Icons.skateboarding),

      // --- MUA SẮM CHI TIẾT ---
      MaterialIconOption(keyName: 'tag', label: 'Thẻ giá', icon: Icons.sell),
      MaterialIconOption(keyName: 'storefront', label: 'Mặt bằng', icon: Icons.storefront),
      MaterialIconOption(keyName: 'shopping_cart_checkout', label: 'Thanh toán', icon: Icons.shopping_cart_checkout),

      // --- HỌC TẬP CHI TIẾT ---
      MaterialIconOption(keyName: 'library_books', label: 'Sách tham khảo', icon: Icons.library_books),
      MaterialIconOption(keyName: 'computer', label: 'Phần mềm', icon: Icons.computer),
      MaterialIconOption(keyName: 'science', label: 'Khoa học', icon: Icons.science),
      MaterialIconOption(keyName: 'history_edu', label: 'Lịch sử', icon: Icons.history_edu),

      // --- ĐỒ UỐNG BỔ SUNG ---
      MaterialIconOption(keyName: 'smoothie', label: 'Sinh tố', icon: Icons.emoji_food_beverage),
      MaterialIconOption(keyName: 'bubble_tea', label: 'Trà sữa', icon: Icons.emoji_food_beverage),
      MaterialIconOption(keyName: 'juice', label: 'Nước ép', icon: Icons.local_drink),

      // --- TIỆN ÍCH KHÁC ---
      MaterialIconOption(keyName: 'laundry', label: 'Giặt ủi', icon: Icons.local_laundry_service),
      MaterialIconOption(keyName: 'dry', label: 'Sấy khô', icon: Icons.dry),
      MaterialIconOption(keyName: 'car_rental', label: 'Thuê xe', icon: Icons.car_rental),
      MaterialIconOption(keyName: 'bike_scooter', label: 'Xe điện', icon: Icons.bike_scooter),
    ];
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<MaterialIconOption> get _filteredIcons {
    final query = _keyword.trim().toLowerCase();
    if (query.isEmpty) return _allIcons;

    return _allIcons.where((item) {
      return item.keyName.toLowerCase().contains(query) ||
          item.label.toLowerCase().contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selectedKey = widget.initialSelectedKey;

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.82,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          children: [
            Text(
              'Chọn icon',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _keyword = value;
                });
              },
              decoration: const InputDecoration(
                hintText: 'Tìm icon... ví dụ: restaurant, car, pay',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _filteredIcons.isEmpty
                  ? const Center(
                child: Text('Không tìm thấy icon phù hợp'),
              )
                  : GridView.builder(
                itemCount: _filteredIcons.length,
                gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.9,
                ),
                itemBuilder: (context, index) {
                  final item = _filteredIcons[index];
                  final isSelected = item.keyName == selectedKey;

                  return InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => Navigator.pop(context, item.keyName),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isSelected
                            ? theme.colorScheme.primaryContainer
                            : theme.colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected
                              ? theme.colorScheme.primary
                              : Colors.transparent,
                          width: 1.5,
                        ),
                      ),
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(item.icon, size: 28),
                          const SizedBox(height: 8),
                          Text(
                            item.label,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.labelSmall,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
// hiện bottom sheet
// có search
// có grid icon
// chọn xong trả về string key
// không phụ thuộc package ngoài