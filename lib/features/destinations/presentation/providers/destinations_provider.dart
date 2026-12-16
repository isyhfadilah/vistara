import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/destination.dart';

/// Data contoh sementara untuk telaah UI User sebelum endpoint API disambungkan.
const _previewDestinations = <Destination>[
  Destination(
    id: 'dest-1',
    name: 'Kawah Putih Ciwidey',
    location: 'Bandung, Jawa Barat',
    price: 85000,
    description:
        'Danau kawah vulkanik dengan air berwarna putih kehijauan yang dikelilingi kabut sejuk dan hutan pegunungan. Cocok untuk kunjungan pagi hari demi pemandangan paling jernih.',
    imageUrl:
        'https://images.unsplash.com/photo-1588668214407-6ea9a6d8c272?auto=format&fit=crop&w=1000&q=80',
  ),
  Destination(
    id: 'dest-2',
    name: 'Pantai Kelingking',
    location: 'Nusa Penida, Bali',
    price: 50000,
    description:
        'Tebing kapur ikonik dengan panorama laut biru jernih dan pasir putih tersembunyi di bawahnya. Salah satu spot matahari terbenam paling populer di Nusa Penida.',
    imageUrl:
        'https://images.unsplash.com/photo-1537996194471-e657df975ab4?auto=format&fit=crop&w=1000&q=80',
  ),
  Destination(
    id: 'dest-3',
    name: 'Bukit Sikunir Dieng',
    location: 'Wonosobo, Jawa Tengah',
    price: 35000,
    description:
        'Destinasi favorit untuk menikmati Golden Sunrise di ketinggian 2.300 mdpl dengan latar deretan puncak gunung Jawa Tengah dan telaga Cebong di bawahnya.',
    imageUrl:
        'https://images.unsplash.com/photo-1501785888041-af3ef285b470?auto=format&fit=crop&w=1000&q=80',
  ),
  Destination(
    id: 'dest-4',
    name: 'Taman Nasional Bromo',
    location: 'Probolinggo, Jawa Timur',
    price: 125000,
    description:
        'Hamparan lautan pasir luas, bukit Teletubbies, dan kawah aktif Gunung Bromo yang megah. Pengalaman wisata alam legendaris untuk keluarga maupun rombongan.',
    imageUrl:
        'https://images.unsplash.com/photo-1589309736404-2e142a2acdf0?auto=format&fit=crop&w=1000&q=80',
  ),
  Destination(
    id: 'dest-5',
    name: 'Desa Wisata Penglipuran',
    location: 'Bangli, Bali',
    price: 50000,
    description:
        'Desa adat yang terkenal dengan arsitektur tradisional seragam, jalan batu yang bersih bebas kendaraan bermotor, dan hutan bambu asri di ujung desa.',
    imageUrl:
        'https://images.unsplash.com/photo-1555400038-63f5ba517a47?auto=format&fit=crop&w=1000&q=80',
  ),
  Destination(
    id: 'dest-6',
    name: 'Pulau Padar',
    location: 'Labuan Bajo, NTT',
    price: 150000,
    description:
        'Trekking ringan menuju puncak bukit dengan pemandangan tiga teluk berpasir beda warna yang membentang luas. Ikon wisata bahari Indonesia Timur.',
    imageUrl:
        'https://images.unsplash.com/photo-1518548419970-58e3b4079ab2?auto=format&fit=crop&w=1000&q=80',
  ),
];

class DestinationSearchNotifier extends Notifier<String> {
  @override
  String build() => '';

  void update(String query) => state = query;

  void clear() => state = '';
}

final destinationSearchProvider =
    NotifierProvider<DestinationSearchNotifier, String>(
  DestinationSearchNotifier.new,
);

final destinationsProvider = Provider<List<Destination>>((ref) {
  return _previewDestinations;
});

final filteredDestinationsProvider = Provider<List<Destination>>((ref) {
  final query = ref.watch(destinationSearchProvider).trim().toLowerCase();
  final items = ref.watch(destinationsProvider);
  if (query.isEmpty) return items;

  return items.where((item) {
    return item.name.toLowerCase().contains(query) ||
        item.location.toLowerCase().contains(query) ||
        item.description.toLowerCase().contains(query);
  }).toList();
});

final destinationByIdProvider =
    Provider.family<Destination?, String>((ref, id) {
  final items = ref.watch(destinationsProvider);
  for (final item in items) {
    if (item.id == id) return item;
  }
  return null;
});
