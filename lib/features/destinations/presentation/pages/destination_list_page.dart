import 'package:flutter/material.dart';

class DestinationListPage extends StatelessWidget {
  const DestinationListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Jelajah destinasi'),
        actions: [
          IconButton(
            tooltip: 'Keluar',
            onPressed: () {},
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Kerangka awal siap. Daftar destinasi akan dihubungkan ke API dosen.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
