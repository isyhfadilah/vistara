import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/destinations_repository.dart';
import '../../domain/destination.dart';

const destinationCategories = <String>[
  'Semua',
  'Gunung',
  'Pantai',
  'Budaya',
  'Disimpan',
];

/// Data katalog pratinjau sebelum pengguna login (endpoint GET /destinations memerlukan bearer token).
const _previewDestinations = <Destination>[
  Destination(
    id: 'dest-6',
    name: 'Pulau Padar',
    location: 'Labuan Bajo, NTT',
    price: 150000,
    category: 'Pantai',
    isFeatured: true,
    description:
        'Trekking ringan menuju puncak bukit dengan pemandangan tiga teluk berpasir beda warna yang membentang luas. Ikon wisata bahari Indonesia Timur.',
    imageUrl:
        'https://images.unsplash.com/photo-1518548419970-58e3b4079ab2?auto=format&fit=crop&w=1200&q=80',
  ),
  Destination(
    id: 'dest-4',
    name: 'Taman Nasional Bromo',
    location: 'Probolinggo, Jawa Timur',
    price: 125000,
    category: 'Gunung',
    isFeatured: true,
    description:
        'Hamparan lautan pasir luas, bukit Teletubbies, dan kawah aktif Gunung Bromo yang megah. Pengalaman wisata alam legendaris untuk keluarga maupun rombongan.',
    imageUrl:
        'https://images.unsplash.com/photo-1589309736404-2e142a2acdf0?auto=format&fit=crop&w=1200&q=80',
  ),
  Destination(
    id: 'dest-1',
    name: 'Kawah Putih Ciwidey',
    location: 'Bandung, Jawa Barat',
    price: 85000,
    category: 'Gunung',
    isFeatured: true,
    description:
        'Danau kawah vulkanik dengan air berwarna putih kehijauan yang dikelilingi kabut sejuk dan hutan pegunungan. Cocok untuk kunjungan pagi hari demi pemandangan paling jernih.',
    imageUrl:
        'https://images.unsplash.com/photo-1588668214407-6ea9a6d8c272?auto=format&fit=crop&w=1200&q=80',
  ),
  Destination(
    id: 'dest-2',
    name: 'Pantai Kelingking',
    location: 'Nusa Penida, Bali',
    price: 50000,
    category: 'Pantai',
    description:
        'Tebing kapur ikonik dengan panorama laut biru jernih dan pasir putih tersembunyi di bawahnya. Salah satu spot matahari terbenam paling populer di Nusa Penida.',
    imageUrl:
        'https://images.unsplash.com/photo-1537996194471-e657df975ab4?auto=format&fit=crop&w=1200&q=80',
  ),
  Destination(
    id: 'dest-3',
    name: 'Bukit Sikunir Dieng',
    location: 'Wonosobo, Jawa Tengah',
    price: 35000,
    category: 'Gunung',
    description:
        'Destinasi favorit untuk menikmati Golden Sunrise di ketinggian 2.300 mdpl dengan latar deretan puncak gunung Jawa Tengah dan telaga Cebong di bawahnya.',
    imageUrl:
        'https://images.unsplash.com/photo-1501785888041-af3ef285b470?auto=format&fit=crop&w=1200&q=80',
  ),
  Destination(
    id: 'dest-5',
    name: 'Desa Wisata Penglipuran',
    location: 'Bangli, Bali',
    price: 50000,
    category: 'Budaya',
    description:
        'Desa adat yang terkenal dengan arsitektur tradisional seragam, jalan batu yang bersih bebas kendaraan bermotor, dan hutan bambu asri di ujung desa.',
    imageUrl:
        'https://images.unsplash.com/photo-1555400038-63f5ba517a47?auto=format&fit=crop&w=1200&q=80',
  ),
];

class DestinationSearchNotifier extends Notifier<String> {
  @override
  String build() => '';

  void update(String query) => state = query;

  void clear() => state = '';
}

class DestinationCategoryNotifier extends Notifier<String> {
  @override
  String build() => 'Semua';

  void select(String category) => state = category;
}

class SavedDestinationsNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => {'dest-6'};

  void toggle(String id) {
    final next = {...state};
    if (!next.add(id)) {
      next.remove(id);
    }
    state = next;
  }
}

final destinationSearchProvider =
    NotifierProvider<DestinationSearchNotifier, String>(
      DestinationSearchNotifier.new,
    );

final destinationCategoryProvider =
    NotifierProvider<DestinationCategoryNotifier, String>(
      DestinationCategoryNotifier.new,
    );

final savedDestinationsProvider =
    NotifierProvider<SavedDestinationsNotifier, Set<String>>(
      SavedDestinationsNotifier.new,
    );

/// Memuat daftar destinasi asli dari API (GET /destinations) segera setelah pengguna login.
final remoteDestinationsProvider = FutureProvider<List<Destination>>((
  ref,
) async {
  final isLoggedIn = ref.watch(authProvider.select((s) => s.isLoggedIn));
  if (!isLoggedIn) {
    return _previewDestinations;
  }

  final repo = ref.watch(destinationsRepositoryProvider);
  final items = await repo.fetchDestinations(page: 1, limit: 50);
  return items;
});

final destinationsProvider = Provider<List<Destination>>((ref) {
  final isLoggedIn = ref.watch(authProvider.select((s) => s.isLoggedIn));
  final asyncItems = ref.watch(remoteDestinationsProvider);

  return asyncItems.when(
    data: (items) => items,
    loading: () => isLoggedIn ? const [] : _previewDestinations,
    error: (_, _) => isLoggedIn ? const [] : _previewDestinations,
  );
});

final featuredDestinationsProvider = Provider<List<Destination>>((ref) {
  final items = ref.watch(destinationsProvider);
  final flagged = items.where((item) => item.isFeatured).toList();
  if (flagged.isNotEmpty) return flagged;
  return items.take(3).toList();
});

final filteredDestinationsProvider = Provider<List<Destination>>((ref) {
  final query = ref.watch(destinationSearchProvider).trim().toLowerCase();
  final category = ref.watch(destinationCategoryProvider);
  final savedIds = ref.watch(savedDestinationsProvider);
  final items = ref.watch(destinationsProvider);

  return items.where((item) {
    final matchesCategory = switch (category) {
      'Semua' => true,
      'Disimpan' => savedIds.contains(item.id),
      _ => item.category == category,
    };
    if (!matchesCategory) return false;

    if (query.isEmpty) return true;
    return item.name.toLowerCase().contains(query) ||
        item.location.toLowerCase().contains(query) ||
        item.description.toLowerCase().contains(query);
  }).toList();
});

final destinationByIdProvider = Provider.family<Destination?, String>((
  ref,
  id,
) {
  final items = ref.watch(destinationsProvider);
  for (final item in items) {
    if (item.id == id) return item;
  }
  return null;
});
