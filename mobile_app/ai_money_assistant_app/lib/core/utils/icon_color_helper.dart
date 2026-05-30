import 'package:flutter/material.dart';

class IconColorHelper {
  IconColorHelper._();

  static Color hexToColor(String? hex) {
    if (hex == null || hex.trim().isEmpty) return Colors.indigo;

    String value = hex.replaceAll('#', '').trim();

    if (value.length == 6) {
      value = 'FF$value';
    }

    return Color(int.parse(value, radix: 16));
  }

  static String colorToHex(Color color) {
    final r = (color.r * 255).round().toRadixString(16).padLeft(2, '0');
    final g = (color.g * 255).round().toRadixString(16).padLeft(2, '0');
    final b = (color.b * 255).round().toRadixString(16).padLeft(2, '0');

    return '#${r}${g}${b}'.toUpperCase();
  }

  // static const Map<String, IconData> iconMap = {
  //   'restaurant': Icons.restaurant,
  //   'directions_car': Icons.directions_car,
  //   'payments': Icons.payments,
  //   'card_giftcard': Icons.card_giftcard,
  //   'shopping_bag': Icons.shopping_bag,
  //   'shopping_cart': Icons.shopping_cart,
  //   'local_mall': Icons.local_mall,
  //   'flight': Icons.flight,
  //   'train': Icons.train,
  //   'directions_bus': Icons.directions_bus,
  //   'two_wheeler': Icons.two_wheeler,
  //   'home': Icons.home,
  //   'house': Icons.house,
  //   'receipt_long': Icons.receipt_long,
  //   'school': Icons.school,
  //   'work': Icons.work,
  //   'medical_services': Icons.medical_services,
  //   'health_and_safety': Icons.health_and_safety,
  //   'fitness_center': Icons.fitness_center,
  //   'fastfood': Icons.fastfood,
  //   'coffee': Icons.coffee,
  //   'lunch_dining': Icons.lunch_dining,
  //   'local_grocery_store': Icons.local_grocery_store,
  //   'store': Icons.store,
  //   'phone_android': Icons.phone_android,
  //   'laptop_mac': Icons.laptop_mac,
  //   'tv': Icons.tv,
  //   'movie': Icons.movie,
  //   'sports_esports': Icons.sports_esports,
  //   'subscriptions': Icons.subscriptions,
  //   'savings': Icons.savings,
  //   'account_balance_wallet': Icons.account_balance_wallet,
  //   'account_balance': Icons.account_balance,
  //   'attach_money': Icons.attach_money,
  //   'volunteer_activism': Icons.volunteer_activism,
  //   'redeem': Icons.redeem,
  //   'pets': Icons.pets,
  //   'child_care': Icons.child_care,
  //   'family_restroom': Icons.family_restroom,
  //   'electric_bolt': Icons.electric_bolt,
  //   'water_drop': Icons.water_drop,
  //   'wifi': Icons.wifi,
  //   'lightbulb': Icons.lightbulb,
  //   'book': Icons.book,
  //   'menu_book': Icons.menu_book,
  //   'music_note': Icons.music_note,
  //   'celebration': Icons.celebration,
  //   'beach_access': Icons.beach_access,
  //   'park': Icons.park,
  //   'checkroom': Icons.checkroom,
  //   'diamond': Icons.diamond,
  //   'spa': Icons.spa,
  //   'local_hospital': Icons.local_hospital,
  //   'local_pharmacy': Icons.local_pharmacy,
  //   'build': Icons.build,
  //   'construction': Icons.construction,
  //   'chair': Icons.chair,
  //   'bed': Icons.bed,
  //   'kitchen': Icons.kitchen,
  //   'bakery_dining': Icons.bakery_dining,
  //   'cake': Icons.cake,
  //   'emoji_transportation': Icons.emoji_transportation,
  //   'public': Icons.public,
  //   'language': Icons.language,
  //   'credit_card': Icons.credit_card,
  //   'sell': Icons.sell,
  //   'inventory_2': Icons.inventory_2,
  //   'category': Icons.category,
  //
  //   'theater_comedy': Icons.theater_comedy,
  //   'local_fire_department': Icons.local_fire_department,
  //   'vpn_key': Icons.vpn_key,
  //   'auto_stories': Icons.auto_stories,
  //   'biotech': Icons.biotech,
  //   'brush': Icons.brush,
  //   'camera_alt': Icons.camera_alt,
  //   'directions_bike': Icons.directions_bike,
  //   'directions_boat': Icons.directions_boat,
  //   'directions_run': Icons.directions_run,
  //   'event_seat': Icons.event_seat,
  //   'hiking': Icons.hiking,
  //   'ice_skating': Icons.ice_skating,
  //   'kayaking': Icons.kayaking,
  //   'meditation': Icons.self_improvement,
  //   'piano': Icons.piano,
  //   'podcasts': Icons.podcasts,
  //   'pool': Icons.pool,
  //   'surfing': Icons.surfing,
  //   'sports_basketball': Icons.sports_basketball,
  //   'sports_soccer': Icons.sports_soccer,
  //   'sports_tennis': Icons.sports_tennis,
  //   'sports_volleyball': Icons.sports_volleyball,
  //   'vpn_lock': Icons.vpn_lock,
  //   'wallet': Icons.wallet,
  //   'currency_exchange': Icons.currency_exchange,
  //   'handshake': Icons.handshake,
  //   'agriculture': Icons.agriculture,
  //   'delivery_dining': Icons.delivery_dining,
  //   'liquor': Icons.liquor,
  //   'drink' : Icons.liquor,
  //   'icecream': Icons.icecream,
  //   'local_pizza': Icons.local_pizza,
  //   'forest': Icons.forest,
  //   'umbrella': Icons.umbrella,
  //   'iron': Icons.iron,
  //   'vaping_rooms': Icons.vaping_rooms,
  //   'insights': Icons.insights,
  //   'local_cafe': Icons.local_cafe,
  //   'local_drink': Icons.local_drink,
  //   'wine_bar': Icons.wine_bar,
  //   'local_bar': Icons.local_bar,
  //   'sports_bar': Icons.sports_bar,
  //   'tea_攜帶': Icons.emoji_food_beverage,
  //
  //
  // };

  static const Map<String, IconData> iconMap = {
    // --- ĂN UỐNG ---
    'restaurant': Icons.restaurant,
    'fastfood': Icons.fastfood,
    'local_pizza': Icons.local_pizza,
    'bakery_dining': Icons.bakery_dining,
    'cake': Icons.cake,
    'icecream': Icons.icecream,
    'coffee': Icons.coffee,
    'liquor': Icons.liquor,
    'lunch_dining': Icons.lunch_dining,

    // --- MUA SẮM ---
    'local_grocery_store': Icons.local_grocery_store,
    'shopping_cart': Icons.shopping_cart,
    'shopping_bag': Icons.shopping_bag,
    'sell': Icons.sell,
    'credit_card': Icons.credit_card,
    'local_mall': Icons.local_mall,
    'store': Icons.store,
    'tag': Icons.sell,
    'storefront': Icons.storefront,
    'shopping_cart_checkout': Icons.shopping_cart_checkout,

    // --- DI CHUYỂN ---
    'directions_car': Icons.directions_car,
    'two_wheeler': Icons.two_wheeler,
    'directions_bike': Icons.directions_bike,
    'directions_bus': Icons.directions_bus,
    'train': Icons.train,
    'flight': Icons.flight,
    'directions_boat': Icons.directions_boat,
    'emoji_transportation': Icons.emoji_transportation,
    'delivery_dining': Icons.delivery_dining,
    'car_rental': Icons.car_rental,
    'bike_scooter': Icons.bike_scooter,

    // --- NHÀ CỬA & TIỆN ÍCH ---
    'home': Icons.home,
    'house': Icons.house,
    'electric_bolt': Icons.electric_bolt,
    'water_drop': Icons.water_drop,
    'wifi': Icons.wifi,
    'lightbulb': Icons.lightbulb,
    'chair': Icons.chair,
    'iron': Icons.iron,
    'build': Icons.build,
    'construction': Icons.construction,
    'bed': Icons.bed,
    'kitchen': Icons.kitchen,
    'garage': Icons.garage,
    'roofing': Icons.roofing,
    'yard': Icons.yard,
    'cleaning_services': Icons.cleaning_services,
    'plumbing': Icons.plumbing,
    'electrical_services': Icons.electrical_services,
    'laundry': Icons.local_laundry_service,
    'dry': Icons.dry,

    // --- SỨC KHỎE & THỂ THAO ---
    'medical_services': Icons.medical_services,
    'local_pharmacy': Icons.local_pharmacy,
    'local_hospital': Icons.local_hospital,
    'health_and_safety': Icons.health_and_safety,
    'fitness_center': Icons.fitness_center,
    'sports_soccer': Icons.sports_soccer,
    'sports_basketball': Icons.sports_basketball,
    'pool': Icons.pool,
    'directions_run': Icons.directions_run,
    'spa': Icons.spa,
    'vaccines': Icons.vaccines,
    'monitor_heart': Icons.monitor_heart,
    'bloodtype': Icons.bloodtype,

    // --- GIẢI TRÍ & DU LỊCH ---
    'movie': Icons.movie,
    'sports_esports': Icons.sports_esports,
    'music_note': Icons.music_note,
    'theater_comedy': Icons.theater_comedy,
    'camera_alt': Icons.camera_alt,
    'beach_access': Icons.beach_access,
    'park': Icons.park,
    'forest': Icons.forest,
    'backpack': Icons.backpack,
    'luggage': Icons.luggage,
    'tour': Icons.tour,
    'compass': Icons.compass_calibration,
    'sailing': Icons.sailing,

    // --- TÀI CHÍNH ---
    'payments': Icons.payments,
    'savings': Icons.savings,
    'currency_exchange': Icons.currency_exchange,
    'insights': Icons.insights,
    'account_balance': Icons.account_balance,
    'account_balance_wallet': Icons.account_balance_wallet,
    'wallet': Icons.wallet,
    'attach_money': Icons.attach_money,
    'receipt_long': Icons.receipt_long,

    // --- HỌC TẬP & CÔNG VIỆC ---
    'school': Icons.school,
    'book': Icons.book,
    'menu_book': Icons.menu_book,
    'auto_stories': Icons.auto_stories,
    'work': Icons.work,
    'laptop_mac': Icons.laptop_mac,
    'phone_android': Icons.phone_android,
    'library_books': Icons.library_books,
    'computer': Icons.computer,
    'science': Icons.science,
    'history_edu': Icons.history_edu,

    // --- ĐỒ UỐNG ---
    'local_cafe': Icons.local_cafe,
    'local_drink': Icons.local_drink,
    'wine_bar': Icons.wine_bar,
    'local_bar': Icons.local_bar,
    'sports_bar': Icons.sports_bar,
    'tea': Icons.emoji_food_beverage,
    'milk': Icons.breakfast_dining,
    'drink': Icons.liquor,
    'smoothie': Icons.emoji_food_beverage,
    'bubble_tea': Icons.emoji_food_beverage,
    'juice': Icons.local_drink,

    // --- GIA ĐÌNH & CON CÁI ---
    'baby_changing_station': Icons.baby_changing_station,
    'crib': Icons.crib,
    'stroller': Icons.stroller,
    'toy': Icons.toys,
    'child_care': Icons.child_care,
    'family_restroom': Icons.family_restroom,
    'elderly': Icons.elderly,

    // --- THÚ CƯNG ---
    'pets': Icons.pets,
    'dog': Icons.pets,
    'cat': Icons.pets,
    'pet_supplies': Icons.pets,

    // --- THỜI TRANG ---
    'checkroom': Icons.checkroom,
    'dress': Icons.checkroom,
    'watch': Icons.watch,
    'diamond': Icons.diamond,

    // --- CÔNG NGHỆ ---
    'tv': Icons.tv,
    'tablet': Icons.tablet,
    'headphones': Icons.headphones,
    'speaker': Icons.speaker,
    'memory': Icons.memory,
    'security': Icons.security,

    // --- SỰ KIỆN ---
    'celebration': Icons.celebration,
    'redeem': Icons.redeem,
    'card_giftcard': Icons.card_giftcard,
    'wedding': Icons.celebration,
    'birthday': Icons.cake,
    'festival': Icons.festival,
    'confirmation_number': Icons.confirmation_number,

    // --- THỂ THAO CHI TIẾT ---
    'golf_course': Icons.golf_course,
    'table_restaurant': Icons.table_restaurant,
    'bowling': Icons.sports_tennis,
    'skateboarding': Icons.skateboarding,
    'hiking': Icons.hiking,
    'ice_skating': Icons.ice_skating,
    'kayaking': Icons.kayaking,
    'meditation': Icons.self_improvement,
    'piano': Icons.piano,
    'podcasts': Icons.podcasts,
    'surfing': Icons.surfing,
    'sports_tennis': Icons.sports_tennis,
    'sports_volleyball': Icons.sports_volleyball,

    // --- KHÁC ---
    'category': Icons.category,
    'volunteer_activism': Icons.volunteer_activism,
    'subscriptions': Icons.subscriptions,
    'vpn_key': Icons.vpn_key,
    'vpn_lock': Icons.vpn_lock,
    'handshake': Icons.handshake,
    'agriculture': Icons.agriculture,
    'public': Icons.public,
    'language': Icons.language,
    'inventory_2': Icons.inventory_2,
    'biotech': Icons.biotech,
    'brush': Icons.brush,
    'event_seat': Icons.event_seat,
    'umbrella': Icons.umbrella,
    'vaping_rooms': Icons.vaping_rooms,
    'local_fire_department': Icons.local_fire_department,
    'lugar': Icons.luggage,
  };

  static IconData stringToIconData(String? value) {
    if (value == null || value.trim().isEmpty) {
      return Icons.category;
    }

    return iconMap[value.trim()] ?? Icons.category;
  }
}