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
