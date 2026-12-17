class Destination {
  const Destination({
    required this.id,
    required this.name,
    required this.location,
    required this.price,
    required this.description,
    this.imageUrl,
    this.category = 'Alam',
    this.isFeatured = false,
  });

  final String id;
  final String name;
  final String location;
  final int price;
  final String description;
  final String? imageUrl;
  final String category;
  final bool isFeatured;

  factory Destination.fromJson(Map<String, dynamic> json) {
    final name = json['name']?.toString() ?? '';
    final location = json['location']?.toString() ?? '';
    final description = json['description']?.toString() ?? '';
    final rawPrice = json['price'];
    final price = switch (rawPrice) {
      int value => value,
      num value => value.round(),
      String value => int.tryParse(value) ?? 0,
      _ => 0,
    };
    final rawImage =
        (json['imageUrl'] ?? json['image_url'] ?? json['image'])?.toString();
    final imageUrl =
        rawImage != null && rawImage.trim().isNotEmpty ? rawImage.trim() : null;
    final rawCategory = json['category']?.toString().trim();

    return Destination(
      id: json['id']?.toString() ?? '',
      name: name,
      location: location,
      price: price,
      description: description,
      imageUrl: imageUrl,
      category: (rawCategory != null && rawCategory.isNotEmpty)
          ? rawCategory
          : _inferCategory('$name $location $description'),
      isFeatured: json['isFeatured'] == true || json['is_featured'] == true,
    );
  }
}

String _inferCategory(String text) {
  final lower = text.toLowerCase();
  if (lower.contains('pantai') ||
      lower.contains('pulau') ||
      lower.contains('laut') ||
      lower.contains('teluk') ||
      lower.contains('bajo')) {
    return 'Pantai';
  }
  if (lower.contains('gunung') ||
      lower.contains('kawah') ||
      lower.contains('bukit') ||
      lower.contains('bromo') ||
      lower.contains('dieng')) {
    return 'Gunung';
  }
  if (lower.contains('desa') ||
      lower.contains('candi') ||
      lower.contains('budaya') ||
      lower.contains('adat') ||
      lower.contains('museum')) {
    return 'Budaya';
  }
  return 'Gunung';
}

String formatRupiah(int amount) {
  if (amount == 0) return 'Gratis';
  final digits = amount.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final fromEnd = digits.length - i;
    buffer.write(digits[i]);
    if (fromEnd > 1 && fromEnd % 3 == 1) {
      buffer.write('.');
    }
  }
  return 'Rp $buffer';
}
