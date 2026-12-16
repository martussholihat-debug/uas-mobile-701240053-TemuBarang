import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'models/barang.dart';
import 'providers/barang_provider.dart';
import 'screens/tambah_barang_screen.dart';
import 'screens/detail_barang_screen.dart';
import 'screens/tentang_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    ChangeNotifierProvider(
      create: (context) => BarangProvider()..muatBarang(),
      child: const TemuBarangApp(),
    ),
  );
}

class TemuBarangApp extends StatelessWidget {
  const TemuBarangApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TemuBarang',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF246BCE),
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F7FB),
        fontFamily: 'Roboto',
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String selectedFilter = 'Semua';
  String searchQuery = '';
  String selectedStatusFilter = 'Semua Status';

  void tampilkanPesan(
    String pesan, {
    Color warna = Colors.green,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(pesan),
        backgroundColor: warna,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // TAMBAH LAPORAN
  Future<void> bukaTambahLaporan() async {
    final hasil = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => const TambahBarangScreen(),
      ),
    );

    if (!mounted || hasil == null) return;

    try {
      final barangBaru = Barang.fromMap(hasil);

      await context.read<BarangProvider>().tambahBarang(barangBaru);

      if (!mounted) return;

      setState(() {
        selectedFilter = 'Semua';
        searchQuery = '';
      });

      tampilkanPesan('Laporan berhasil disimpan!');
    } catch (e) {
      if (!mounted) return;

      tampilkanPesan(
        'Gagal menyimpan laporan: $e',
        warna: Colors.red,
      );
    }
  }

  // DETAIL, EDIT, DAN HAPUS LAPORAN
  Future<void> bukaDetailBarang(Barang item) async {
    final dataBarang = item.toMap();

    dataBarang['icon'] = item.icon;

    final hasil = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => DetailBarangScreen(
          barang: dataBarang,
        ),
      ),
    );

    if (!mounted || hasil == null) return;

    try {
      final provider = context.read<BarangProvider>();
      final id = item.id;

      if (id == null) {
        throw Exception('ID laporan tidak ditemukan.');
      }

      // HAPUS LAPORAN
      if (hasil['hapus'] == true) {
        await provider.hapusBarang(id);

        if (!mounted) return;

        tampilkanPesan('Laporan berhasil dihapus!');
        return;
      }
      // EDIT LAPORAN
      hasil['id'] = id;

      // Mempertahankan status laporan sebelumnya
      hasil['status'] ??= item.status;

      final barangDiubah = Barang.fromMap(hasil);

      await provider.ubahBarang(barangDiubah);

      if (!mounted) return;

      tampilkanPesan('Laporan berhasil diperbarui!');
    } catch (e) {
      if (!mounted) return;

      tampilkanPesan(
        'Gagal memproses laporan: $e',
        warna: Colors.red,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BarangProvider>();
    final barang = provider.daftarBarang;

    final hasil = barang.where((item) {
      final cocokFilter = selectedFilter == 'Semua' ||
        item.jenis == selectedFilter;

      final cocokStatus = selectedStatusFilter == 'Semua Status' ||
        item.status == selectedStatusFilter;

      final cocokCari = item.nama
          .toLowerCase()
          .contains(searchQuery.toLowerCase());

      return cocokFilter && cocokStatus && cocokCari;
    }).toList();

    final jumlahHilang =
        barang.where((item) => item.jenis == 'Hilang').length;

    final jumlahDitemukan =
        barang.where((item) => item.jenis == 'Ditemukan').length;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            Container(
              width: 43,
              height: 43,
              decoration: BoxDecoration(
                color: const Color(0xFFEAF1FF),
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Icon(
                Icons.travel_explore_rounded,
                color: Color(0xFF246BCE),
                size: 27,
              ),
            ),
            const SizedBox(width: 11),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TemuBarang',
                  style: TextStyle(
                    color: Color(0xFF183B70),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Portal barang hilang & ditemukan',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ],
        ),

        // TOMBOL TENTANG DAN MUAT ULANG
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const TentangScreen(),
                ),
              );
            },
            tooltip: 'Tentang TemuBarang',
            icon: const Icon(
              Icons.info_outline,
              color: Color(0xFF183B70),
            ),
          ),
          IconButton(
            onPressed: () {
              context.read<BarangProvider>().muatBarang();
            },
            tooltip: 'Muat ulang laporan',
            icon: const Icon(
              Icons.refresh_rounded,
              color: Color(0xFF183B70),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),

      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Halo, Mahasiswa! 👋',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF183B70),
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Kehilangan sesuatu? Temukan kembali di sini.',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 22),

                // BANNER UTAMA
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(23),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF2878E5),
                        Color(0xFF174A91),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(23),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF246BCE)
                            .withValues(alpha: 0.20),
                        blurRadius: 15,
                        offset: const Offset(0, 7),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.search_rounded,
                        color: Colors.white,
                        size: 38,
                      ),
                      const SizedBox(height: 13),
                      const Text(
                        'Barang Hilang atau Ditemukan?',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Laporkan barangmu dan bantu orang lain '
                        'menemukan kembali barang miliknya.',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: bukaTambahLaporan,
                          icon: const Icon(Icons.add_circle_outline),
                          label: const Text(
                            'Buat Laporan Sekarang',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: const Color(0xFF246BCE),
                            padding: const EdgeInsets.symmetric(
                              vertical: 15,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(13),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 26),

                // RINGKASAN
                _judulBagian('Ringkasan Laporan'),
                const SizedBox(height: 13),

                Row(
                  children: [
                    Expanded(
                      child: _summaryCard(
                        'Total',
                        barang.length.toString(),
                        Icons.inventory_2_outlined,
                        const Color(0xFFEAF1FF),
                        const Color(0xFF246BCE),
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: _summaryCard(
                        'Hilang',
                        jumlahHilang.toString(),
                        Icons.search_off_rounded,
                        const Color(0xFFFFEEEE),
                        Colors.red,
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: _summaryCard(
                        'Ditemukan',
                        jumlahDitemukan.toString(),
                        Icons.check_circle_outline,
                        const Color(0xFFE7F8EE),
                        Colors.green,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 27),

                // PENCARIAN
                _judulBagian('Cari Barang'),
                const SizedBox(height: 12),

                TextField(
                  onChanged: (value) {
                    setState(() {
                      searchQuery = value;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Masukkan nama barang...',
                    hintStyle: const TextStyle(fontSize: 13),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: Color(0xFF246BCE),
                    ),
                    suffixIcon: searchQuery.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              setState(() {
                                searchQuery = '';
                              });
                            },
                            icon: const Icon(Icons.close),
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 16,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 26),

                // DAFTAR LAPORAN
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _judulBagian('Daftar Laporan'),
                    Text(
                      '${hasil.length} barang',
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // FILTER
                Wrap(
                  spacing: 9,
                  children: ['Semua', 'Hilang', 'Ditemukan'].map((filter) {
                    final aktif = selectedFilter == filter;

                    return ChoiceChip(
                      label: Text(filter),
                      selected: aktif,
                      showCheckmark: false,
                      selectedColor: const Color(0xFF246BCE),
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        color: aktif ? Colors.white : Colors.black87,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            selectedFilter = filter;
                          });
                        }
                      },
                    );
                  }).toList(),
                ),

                const SizedBox(height: 12),

                // FILTER STATUS LAPORAN
                const Text(
                  'Filter Status:',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF183B70),
                  ),
                ),

                const SizedBox(height: 8),

                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    'Semua Status',
                    'Aktif',
                    'Dalam Proses',
                    'Selesai',
                  ].map((status) {
                final aktif = selectedStatusFilter == status;

                return ChoiceChip(
                  label: Text(status),
                  selected: aktif,
                  showCheckmark: false,
                  selectedColor: const Color(0xFF246BCE),
                  backgroundColor: Colors.white,
                  labelStyle: TextStyle(
                    color: aktif ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                  ),
                  onSelected: (selected) {
                    if (selected) {
                      setState(() {
                        selectedStatusFilter = status;
                      });
                    }
                  },
                );
              }).toList(),
            ),
                const SizedBox(height: 16),

                // STATUS MEMUAT
                if (provider.sedangMemuat)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 45),
                    child: Center(
                      child: Column(
                        children: [
                          CircularProgressIndicator(
                            color: Color(0xFF246BCE),
                          ),
                          SizedBox(height: 13),
                          Text(
                            'Memuat data laporan...',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )

                // STATUS ERROR
                else if (provider.pesanError != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 48,
                          color: Colors.red,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Gagal Memuat Data',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF183B70),
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          provider.pesanError!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 14),
                        ElevatedButton.icon(
                          onPressed: () {
                            context.read<BarangProvider>().muatBarang();
                          },
                          icon: const Icon(Icons.refresh),
                          label: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  )

                // DATA KOSONG
                else if (hasil.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(30),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: const Color(0xFFEAEFF5),
                      ),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.inventory_2_outlined,
                          size: 55,
                          color: Color(0xFF9AA8BC),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          barang.isEmpty
                              ? 'Belum Ada Laporan'
                              : 'Barang Tidak Ditemukan',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: Color(0xFF183B70),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          barang.isEmpty
                              ? 'Ayo buat laporan barang hilang atau ditemukan.'
                              : 'Coba gunakan kata kunci atau filter lain.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                        if (barang.isEmpty) ...[
                          const SizedBox(height: 16),
                          OutlinedButton.icon(
                            onPressed: bukaTambahLaporan,
                            icon: const Icon(Icons.add),
                            label: const Text('Buat Laporan'),
                          ),
                        ],
                      ],
                    ),
                  )

                // KARTU LAPORAN
                else
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final jumlahKolom =
                          constraints.maxWidth > 750 ? 2 : 1;

                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: hasil.length,
                        gridDelegate:
                            SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: jumlahKolom,
                          crossAxisSpacing: 13,
                          mainAxisSpacing: 13,
                          mainAxisExtent: 125,
                        ),
                        itemBuilder: (context, index) {
                          return _kartuBarang(hasil[index]);
                        },
                      );
                    },
                  ),

                const SizedBox(height: 30),

                const Center(
                  child: Text(
                    'TemuBarang © 2026',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 7),
                const Center(
                  child: Text(
                    'Bersama Menemukan Kembali',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 11,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // JUDUL BAGIAN
  Widget _judulBagian(String judul) {
    return Text(
      judul,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Color(0xFF183B70),
      ),
    );
  }

  // KARTU RINGKASAN
  Widget _summaryCard(
    String judul,
    String angka,
    IconData ikon,
    Color latar,
    Color warnaIkon,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 15,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFEAEFF5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: latar,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              ikon,
              color: warnaIkon,
              size: 20,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            angka,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 21,
              color: Color(0xFF183B70),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            judul,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  // KARTU BARANG
  Widget _kartuBarang(Barang item) {
    final hilang = item.jenis == 'Hilang';
    final foto = item.foto;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        borderRadius: BorderRadius.circular(17),
        onTap: () => bukaDetailBarang(item),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            border: Border.all(
              color: const Color(0xFFEAEFF5),
            ),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: foto is Uint8List
                    ? Image.memory(
                        foto,
                        width: 62,
                        height: 62,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return _placeholderFoto(item.icon);
                        },
                      )
                    : _placeholderFoto(item.icon),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      item.nama,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Color(0xFF183B70),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      item.kategori,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 13,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            item.lokasi,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 5),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: hilang
                          ? const Color(0xFFFFEEEE)
                          : const Color(0xFFE7F8EE),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      item.jenis,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: hilang ? Colors.red : Colors.green,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Icon(
                    Icons.arrow_forward_ios,
                    size: 13,
                    color: Colors.grey,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // FOTO DEFAULT JIKA BELUM ADA FOTO
  Widget _placeholderFoto(IconData ikon) {
    return Container(
      width: 62,
      height: 62,
      color: const Color(0xFFEAF1FF),
      child: Icon(
        ikon,
        size: 30,
        color: const Color(0xFF246BCE),
      ),
    );
  }
}
