
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/barang.dart';
import '../providers/barang_provider.dart';
import 'tambah_barang_screen.dart';

class DetailBarangScreen extends StatelessWidget {
  final Map<String, dynamic> barang;

  const DetailBarangScreen({
    super.key,
    required this.barang,
  });

  Future<void> editLaporan(BuildContext context) async {
    final hasil = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => TambahBarangScreen(
          dataAwal: barang,
        ),
      ),
    );

    if (hasil != null && context.mounted) {
      Navigator.pop(context, hasil);
    }
  }

  Future<void> hapusLaporan(BuildContext context) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        title: const Text(
          'Hapus Laporan?',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF183B70),
          ),
        ),
        content: const Text(
          'Apakah kamu yakin ingin menghapus laporan barang ini? '
          'Data yang dihapus tidak dapat dikembalikan.',
          style: TextStyle(height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text(
              'Batal',
              style: TextStyle(color: Colors.grey),
            ),
          ),
          ElevatedButton.icon(
            onPressed: () => Navigator.pop(dialogContext, true),
            icon: const Icon(Icons.delete_outline, size: 18),
            label: const Text('Hapus'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9),
              ),
            ),
          ),
        ],
      ),
    );

    if (konfirmasi == true && context.mounted) {
      Navigator.pop(context, {'hapus': true});
    }
  }

  Future<void> hubungiPelapor(BuildContext context) async {
    String kontak = barang['kontak']?.toString().trim() ?? '';

    if (kontak.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nomor kontak pelapor belum tersedia.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    String nomor = kontak.replaceAll(RegExp(r'\D'), '');

    if (nomor.startsWith('0')) {
      nomor = '62${nomor.substring(1)}';
    } else if (nomor.startsWith('8')) {
      nomor = '62$nomor';
    }

    if (nomor.length < 10 || nomor.length > 15) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Format nomor WhatsApp tidak valid.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    const pesan =
        'Halo, saya melihat laporan barang di aplikasi TemuBarang. '
        'Saya ingin bertanya lebih lanjut mengenai barang tersebut.';

    final url = Uri.https(
      'wa.me',
      '/$nomor',
      {'text': pesan},
    );

    try {
      final berhasil = await launchUrl(url);

      if (!berhasil && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('WhatsApp tidak dapat dibuka. Silakan coba lagi.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Terjadi kesalahan saat membuka WhatsApp.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Color warnaStatus(String status) {
    switch (status) {
      case 'Dalam Proses':
        return Colors.orange;
      case 'Selesai':
        return Colors.green;
      default:
        return const Color(0xFF246BCE);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hilang = barang['jenis'] == 'Hilang';

    final tanggal = barang['tanggal'] != null
        ? DateTime.tryParse(barang['tanggal'].toString())
        : null;

    final foto = barang['foto'];

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        title: const Text(
          'Detail Barang',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF183B70),
        elevation: 0,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 750),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // FOTO DAN NAMA BARANG
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(15),
                        child: foto is Uint8List
                            ? Image.memory(
                                foto,
                                width: double.infinity,
                                height: 260,
                                fit: BoxFit.cover,
                              )
                            : Container(
                                width: double.infinity,
                                height: 180,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEAF1FF),
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                child: Icon(
                                  barang['icon'] is IconData
                                      ? barang['icon'] as IconData
                                      : Icons.inventory_2,
                                  size: 75,
                                  color: const Color(0xFF246BCE),
                                ),
                              ),
                      ),

                      const SizedBox(height: 18),

                      Text(
                        barang['nama'] ?? '-',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF183B70),
                        ),
                      ),

                      const SizedBox(height: 12),

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: hilang
                              ? const Color(0xFFFFEEEE)
                              : const Color(0xFFE7F8EE),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          barang['jenis'] ?? '-',
                          style: TextStyle(
                            color: hilang ? Colors.red : Colors.green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                const Text(
                  'Informasi Barang',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF183B70),
                  ),
                ),

                const SizedBox(height: 12),

                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      informasi(
                        Icons.category_outlined,
                        'Kategori',
                        barang['kategori'] ?? '-',
                      ),
                      informasi(
                        Icons.location_on_outlined,
                        'Lokasi',
                        barang['lokasi'] ?? '-',
                      ),
                      informasi(
                        Icons.calendar_month,
                        'Tanggal Kejadian',
                        tanggal == null
                            ? '-'
                            : '${tanggal.day}/${tanggal.month}/${tanggal.year}',
                      ),
                      informasi(
                        Icons.description_outlined,
                        'Deskripsi',
                        barang['deskripsi'] ?? '-',
                      ),
                      informasi(
                        Icons.phone_outlined,
                        'Nomor Kontak',
                        barang['kontak'] ?? '-',
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                // STATUS LAPORAN
                const Text(
                  'Status Laporan',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF183B70),
                  ),
                ),

                const SizedBox(height: 12),

                StatefulBuilder(
                  builder: (context, setStatusState) {
                    String statusSekarang =
                        barang['status']?.toString() ?? 'Aktif';

                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Pilih perkembangan laporan:',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          const SizedBox(height: 12),

                          DropdownButtonFormField<String>(
                            initialValue: statusSekarang,
                            isExpanded: true,
                            decoration: InputDecoration(
                              prefixIcon: const Icon(
                                Icons.info_outline,
                                color: Color(0xFF246BCE),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'Aktif',
                                child: Text('Aktif'),
                              ),
                              DropdownMenuItem(
                                value: 'Dalam Proses',
                                child: Text('Dalam Proses'),
                              ),
                              DropdownMenuItem(
                                value: 'Selesai',
                                child: Text('Selesai'),
                              ),
                            ],
                            onChanged: (nilai) async {
                              if (nilai == null ||
                                  nilai == statusSekarang) {
                                return;
                              }

                              try {
                                final dataBarang =
                                    Barang.fromMap(barang);

                                await context
                                    .read<BarangProvider>()
                                    .ubahStatusBarang(
                                      dataBarang,
                                      nilai,
                                    );

                                setStatusState(() {
                                  statusSekarang = nilai;
                                  barang['status'] = nilai;
                                });

                                if (context.mounted) {
                                  ScaffoldMessenger.of(context)
                                      .showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Status berhasil diubah menjadi $nilai',
                                      ),
                                      backgroundColor: Colors.green,
                                    ),
                                  );
                                }
                              } catch (e) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context)
                                      .showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Gagal mengubah status: $e',
                                      ),
                                      backgroundColor: Colors.red,
                                    ),
                                  );
                                }
                              }
                            },
                          ),

                          const SizedBox(height: 14),

                          Row(
                            children: [
                              Icon(
                                Icons.circle,
                                size: 12,
                                color: warnaStatus(statusSekarang),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Status saat ini: $statusSekarang',
                                style: TextStyle(
                                  color: warnaStatus(statusSekarang),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),

                const SizedBox(height: 28),

                // BAGIAN TOMBOL AKSI
                const Text(
                  'Aksi Laporan',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF183B70),
                  ),
                ),

                const SizedBox(height: 14),

                // TOMBOL EDIT
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: () => editLaporan(context),
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text(
                      'Edit Laporan',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFFA726),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // TOMBOL HUBUNGI PELAPOR
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: () => hubungiPelapor(context),
                    icon: const Icon(Icons.chat_outlined),
                    label: const Text(
                      'Hubungi Pelapor',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF25A55B),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // TOMBOL HAPUS
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton.icon(
                    onPressed: () => hapusLaporan(context),
                    icon: const Icon(Icons.delete_outline),
                    label: const Text(
                      'Hapus Laporan',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      backgroundColor: Colors.white,
                      side: const BorderSide(
                        color: Color(0xFFFFCDD2),
                        width: 1.3,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 25),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget informasi(IconData icon, String judul, String isi) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: const Color(0xFF246BCE),
            size: 23,
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  judul,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  isi,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}