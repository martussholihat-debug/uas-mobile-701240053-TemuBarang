
import 'package:material_ui/material_ui.dart';

class TentangScreen extends StatelessWidget {
  const TentangScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const biru = Color(0xFF183B70);
    const biruTerang = Color(0xFF246BCE);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        title: const Text(
          'Tentang TemuBarang',
          style: TextStyle(
            color: biru,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: biru,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF1FF),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Icon(
                  Icons.travel_explore_rounded,
                  size: 65,
                  color: biruTerang,
                ),
              ),
            ),
            const SizedBox(height: 18),
            const Center(
              child: Text(
                'TemuBarang',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: biru,
                ),
              ),
            ),
            const SizedBox(height: 6),
            const Center(
              child: Text(
                'Aplikasi Pelaporan Barang Hilang dan Ditemukan',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey,
                ),
              ),
            ),
            const SizedBox(height: 28),

            _judul('Tentang Aplikasi'),
            _kartu(
              'TemuBarang merupakan aplikasi yang membantu '
              'pengguna melaporkan barang hilang dan barang '
              'yang ditemukan. Aplikasi ini memudahkan pengguna '
              'mencari informasi barang serta menghubungi '
              'pelapor untuk proses tindak lanjut.',
              Icons.info_outline,
            ),

            const SizedBox(height: 20),
            _judul('Tujuan Aplikasi'),
            _kartu(
              'Menyediakan sarana pelaporan barang hilang dan '
              'ditemukan agar informasi lebih mudah diakses, '
              'dikelola, dan membantu mempertemukan pemilik '
              'dengan barang miliknya.',
              Icons.flag_outlined,
            ),

            const SizedBox(height: 20),
            _judul('Fitur Utama'),
            _fitur(Icons.add_circle_outline, 'Tambah laporan barang'),
            _fitur(Icons.edit_outlined, 'Edit informasi laporan'),
            _fitur(Icons.delete_outline, 'Hapus laporan'),
            _fitur(Icons.search, 'Pencarian dan filter barang'),
            _fitur(Icons.storage, 'Penyimpanan data SQLite'),
            _fitur(Icons.phone, 'Menghubungi pelapor melalui WhatsApp'),

            const SizedBox(height: 20),
            _judul('Informasi Pengembang'),
            _kartu(
              'Nama Aplikasi: TemuBarang\n'
              'Platform: Android\n'
              'Framework: Flutter\n'
              'Database: SQLite\n'
              'Mata Kuliah: Pemrograman Mobile',
              Icons.person_outline,
            ),

            const SizedBox(height: 25),
            const Center(
              child: Text(
                'TemuBarang © 2026',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(height: 15),
          ],
        ),
      ),
    );
  }

  Widget _judul(String judul) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        judul,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Color(0xFF183B70),
        ),
      ),
    );
  }

  Widget _kartu(String isi, IconData ikon) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFEAEFF5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(ikon, color: const Color(0xFF246BCE), size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              isi,
              style: const TextStyle(
                fontSize: 13,
                height: 1.6,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _fitur(IconData ikon, String judul) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        children: [
          Icon(ikon, color: const Color(0xFF246BCE)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              judul,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const Icon(
            Icons.check_circle,
            color: Colors.green,
            size: 18,
          ),
        ],
      ),
    );
  }
}
