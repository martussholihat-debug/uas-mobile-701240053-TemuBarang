
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';

class TambahBarangScreen extends StatefulWidget {
  final Map<String, dynamic>? dataAwal;

  const TambahBarangScreen({
    super.key,
    this.dataAwal,
  });

  @override
  State<TambahBarangScreen> createState() =>
      _TambahBarangScreenState();
}

class _TambahBarangScreenState extends State<TambahBarangScreen> {
  final _formKey = GlobalKey<FormState>();

  final namaController = TextEditingController();
  final lokasiController = TextEditingController();
  final deskripsiController = TextEditingController();
  final kontakController = TextEditingController();

  String jenis = 'Hilang';
  String? kategori;
  DateTime? tanggal;
  Uint8List? fotoBarang;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();

    final data = widget.dataAwal;

    if (data != null) {
      namaController.text = data['nama'] ?? '';
      lokasiController.text = data['lokasi'] ?? '';
      deskripsiController.text = data['deskripsi'] ?? '';
      kontakController.text = data['kontak'] ?? '';

      jenis = data['jenis'] ?? 'Hilang';
      kategori = data['kategori'];

      if (data['tanggal'] != null) {
        tanggal = DateTime.tryParse(
          data['tanggal'].toString(),
        );
      }

      if (data['foto'] is Uint8List) {
        fotoBarang = data['foto'] as Uint8List;
      }
    }
  }

  @override
  void dispose() {
    namaController.dispose();
    lokasiController.dispose();
    deskripsiController.dispose();
    kontakController.dispose();
    super.dispose();
  }

  // PILIH FOTO DARI KAMERA ATAU GALERI
  Future<void> pilihFoto(ImageSource sumber) async {
    try {
      final XFile? foto = await _picker.pickImage(
        source: sumber,
        imageQuality: 75,
        maxWidth: 1200,
      );

      if (foto != null) {
        final bytes = await foto.readAsBytes();

        if (!mounted) return;

        setState(() {
          fotoBarang = bytes;
        });
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengambil foto: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // PILIH TANGGAL KEJADIAN
  Future<void> pilihTanggal() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: tanggal ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (hasil != null) {
      setState(() {
        tanggal = hasil;
      });
    }
  }

  // SIMPAN LAPORAN
  void simpanLaporan() {
    if (!_formKey.currentState!.validate()) return;

    if (tanggal == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Pilih tanggal kejadian terlebih dahulu!',
          ),
        ),
      );
      return;
    }

    final data = {
      'nama': namaController.text.trim(),
      'kategori': kategori!,
      'lokasi': lokasiController.text.trim(),
      'jenis': jenis,
      'deskripsi': deskripsiController.text.trim(),
      'kontak': kontakController.text.trim(),
      'tanggal': tanggal!.toIso8601String(),
      'icon': Icons.inventory_2,
      'foto': fotoBarang,
    };

    Navigator.pop(context, data);
  }

  // JUDUL FIELD
  Widget judulField(String judul, {bool wajib = true}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Text(
            judul,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          if (wajib)
            const Text(
              ' *',
              style: TextStyle(color: Colors.red),
            ),
        ],
      ),
    );
  }

  // DEKORASI INPUT
  InputDecoration dekorasiInput({
    required String hint,
    IconData? icon,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: icon == null ? null : Icon(icon),
      filled: true,
      fillColor: const Color(0xFFF8FAFD),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Color(0xFFE0E6EF),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Color(0xFFE0E6EF),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Color(0xFF246BCE),
          width: 1.5,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const biru = Color(0xFF246BCE);
    const navy = Color(0xFF183B70);

    final modeEdit = widget.dataAwal != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FC),
      appBar: AppBar(
        title: Text(
          modeEdit ? 'Edit Laporan' : 'Tambah Laporan',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: navy,
        elevation: 0,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 750),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    modeEdit
                        ? 'Ubah Laporan Barang'
                        : 'Laporkan Barang',
                    style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      color: navy,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Bantu temukan barang yang hilang atau kembalikan '
                    'barang kepada pemiliknya.',
                    style: TextStyle(
                      color: Colors.grey,
                      height: 1.5,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // JENIS LAPORAN
                  _sectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        judulField('Jenis Laporan'),
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            Expanded(
                              child: _jenisButton(
                                'Hilang',
                                Icons.search,
                                Colors.orange,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _jenisButton(
                                'Ditemukan',
                                Icons.check_circle_outline,
                                Colors.green,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // FOTO BARANG
                  _sectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        judulField(
                          'Foto Barang',
                          wajib: false,
                        ),
                        const SizedBox(height: 12),

                        if (fotoBarang != null)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.memory(
                              fotoBarang!,
                              width: double.infinity,
                              height: 190,
                              fit: BoxFit.cover,
                              errorBuilder: (
                                context,
                                error,
                                stackTrace,
                              ) {
                                return Container(
                                  height: 190,
                                  alignment: Alignment.center,
                                  color: const Color(0xFFF1F6FD),
                                  child: const Icon(
                                    Icons.broken_image_outlined,
                                    size: 45,
                                    color: Colors.grey,
                                  ),
                                );
                              },
                            ),
                          )
                        else
                          Container(
                            width: double.infinity,
                            height: 150,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F6FD),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFFB8CCE8),
                              ),
                            ),
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.add_a_photo_outlined,
                                  size: 42,
                                  color: biru,
                                ),
                                SizedBox(height: 10),
                                Text(
                                  'Belum Ada Foto Barang',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: navy,
                                  ),
                                ),
                                SizedBox(height: 5),
                                Text(
                                  'Ambil foto atau pilih dari galeri',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),

                        const SizedBox(height: 12),

                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () =>
                                    pilihFoto(ImageSource.camera),
                                icon: const Icon(
                                  Icons.camera_alt_outlined,
                                ),
                                label: const Text('Kamera'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: biru,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 13,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () =>
                                    pilihFoto(ImageSource.gallery),
                                icon: const Icon(
                                  Icons.photo_library_outlined,
                                ),
                                label: const Text('Galeri'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: biru,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 13,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),

                        if (fotoBarang != null)
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: () {
                                setState(() {
                                  fotoBarang = null;
                                });
                              },
                              icon: const Icon(Icons.delete_outline),
                              label: const Text('Hapus Foto'),
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.red,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // INFORMASI BARANG
                  _sectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Informasi Barang',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: navy,
                          ),
                        ),
                        const SizedBox(height: 20),

                        judulField('Nama Barang'),
                        TextFormField(
                          controller: namaController,
                          decoration: dekorasiInput(
                            hint: 'Contoh: Dompet hitam',
                            icon: Icons.inventory_2_outlined,
                          ),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                                  ? 'Nama barang wajib diisi'
                                  : null,
                        ),

                        const SizedBox(height: 18),

                        judulField('Kategori Barang'),
                        DropdownButtonFormField<String>(
                          initialValue: kategori,
                          decoration: dekorasiInput(
                            hint: 'Pilih kategori barang',
                            icon: Icons.category_outlined,
                          ),
                          items: [
                            'Elektronik',
                            'Aksesoris',
                            'Dokumen',
                            'Peralatan',
                            'Pakaian',
                            'Lainnya',
                          ].map((value) {
                            return DropdownMenuItem(
                              value: value,
                              child: Text(value),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() => kategori = value);
                          },
                          validator: (value) =>
                              value == null
                                  ? 'Pilih kategori barang'
                                  : null,
                        ),

                        const SizedBox(height: 18),

                        judulField('Lokasi Kejadian'),
                        TextFormField(
                          controller: lokasiController,
                          decoration: dekorasiInput(
                            hint: 'Contoh: Perpustakaan kampus',
                            icon: Icons.location_on_outlined,
                          ),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                                  ? 'Lokasi wajib diisi'
                                  : null,
                        ),

                        const SizedBox(height: 18),

                        judulField('Tanggal Kejadian'),
                        InkWell(
                          onTap: pilihTanggal,
                          borderRadius: BorderRadius.circular(12),
                          child: InputDecorator(
                            decoration: dekorasiInput(
                              hint: 'Pilih tanggal kejadian',
                              icon: Icons.calendar_month,
                            ),
                            child: Text(
                              tanggal == null
                                  ? 'Pilih tanggal kejadian'
                                  : '${tanggal!.day}/${tanggal!.month}/${tanggal!.year}',
                              style: TextStyle(
                                color: tanggal == null
                                    ? Colors.grey
                                    : Colors.black87,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 18),

                        judulField('Deskripsi Barang'),
                        TextFormField(
                          controller: deskripsiController,
                          maxLines: 4,
                          decoration: dekorasiInput(
                            hint: 'Jelaskan warna, bentuk, ciri-ciri, '
                                'atau kondisi barang...',
                          ),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                                  ? 'Deskripsi wajib diisi'
                                  : null,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // INFORMASI KONTAK
                  _sectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Informasi Kontak',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: navy,
                          ),
                        ),
                        const SizedBox(height: 18),

                        judulField('Nomor Kontak'),
                        TextFormField(
                          controller: kontakController,
                          keyboardType: TextInputType.phone,
                          decoration: dekorasiInput(
                            hint: 'Contoh: 08xxxxxxxxxx',
                            icon: Icons.phone_outlined,
                          ),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                                  ? 'Nomor kontak wajib diisi'
                                  : null,
                        ),

                        const SizedBox(height: 8),
                        const Text(
                          'Pastikan nomor kontak aktif agar mudah '
                          'dihubungi oleh pengguna lain.',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // TOMBOL SIMPAN
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton.icon(
                      onPressed: simpanLaporan,
                      icon: const Icon(Icons.save_outlined),
                      label: Text(
                        modeEdit
                            ? 'Simpan Perubahan'
                            : 'Simpan Laporan',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: biru,
                        foregroundColor: Colors.white,
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  const Center(
                    child: Text(
                      '* Wajib diisi. Foto barang bersifat opsional.',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // KARTU BAGIAN
  Widget _sectionCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  // TOMBOL JENIS LAPORAN
  Widget _jenisButton(
    String value,
    IconData icon,
    Color warna,
  ) {
    final terpilih = jenis == value;

    return InkWell(
      onTap: () {
        setState(() {
          jenis = value;
        });
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          color: terpilih
              ? warna.withValues(alpha: 0.10)
              : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: terpilih
                ? warna
                : Colors.grey.shade300,
            width: terpilih ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: warna,
              size: 27,
            ),
            const SizedBox(height: 7),
            Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: terpilih ? warna : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}