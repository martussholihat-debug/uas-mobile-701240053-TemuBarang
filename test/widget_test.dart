
import 'package:flutter_test/flutter_test.dart';
import 'package:temu_barang/models/barang.dart';

void main() {
  group('Pengujian Model Barang', () {
    test('Data Barang berhasil diubah menjadi Map dan dikembalikan', () {
      // Membuat objek Barang
      final barang = Barang(
        id: 1,
        nama: 'Tas Biru',
        kategori: 'Tas',
        lokasi: 'Kampus UIN STS Jambi',
        jenis: 'Hilang',
        deskripsi: 'Tas berwarna biru tertinggal di kelas.',
        kontak: '081234567890',
        tanggal: '11-12-2026',
      );

      // Mengubah objek Barang menjadi Map
      final dataMap = barang.toMap();

      // Mengubah Map kembali menjadi objek Barang
      final hasil = Barang.fromMap(dataMap);

      // Memeriksa apakah data tetap sama
      expect(hasil.id, 1);
      expect(hasil.nama, 'Tas Biru');
      expect(hasil.kategori, 'Tas');
      expect(hasil.lokasi, 'Kampus UIN STS Jambi');
      expect(hasil.jenis, 'Hilang');
      expect(
        hasil.deskripsi,
        'Tas berwarna biru tertinggal di kelas.',
      );
      expect(hasil.kontak, '081234567890');
      expect(hasil.tanggal, '11-12-2026');
    });
  });
}