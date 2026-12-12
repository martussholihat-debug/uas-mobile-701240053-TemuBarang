import 'package:material_ui/material_ui.dart';
import '../models/barang.dart';
import '../services/database_helper.dart';

class BarangProvider extends ChangeNotifier {
  final DatabaseHelper _database = DatabaseHelper.instance;

  List<Barang> _daftarBarang = [];

  bool _sedangMemuat = false;
  String? _pesanError;

  List<Barang> get daftarBarang => _daftarBarang;

  bool get sedangMemuat => _sedangMemuat;

  String? get pesanError => _pesanError;

  // Mengambil semua laporan dari database
  Future<void> muatBarang() async {
    _sedangMemuat = true;
    _pesanError = null;
    notifyListeners();

    try {
      final hasil = await _database.getAllBarang();

      _daftarBarang = hasil
          .map((data) => Barang.fromMap(data))
          .toList();
    } catch (e) {
      _pesanError = 'Gagal memuat laporan: $e';
    } finally {
      _sedangMemuat = false;
      notifyListeners();
    }
  }

  // Menambahkan laporan baru
  Future<void> tambahBarang(Barang barang) async {
    try {
      await _database.insertBarang(barang.toMap());
      await muatBarang();
    } catch (e) {
      _pesanError = 'Gagal menambahkan laporan: $e';
      notifyListeners();
      rethrow;
    }
  }

  // Mengubah laporan
  Future<void> ubahBarang(Barang barang) async {
    try {
      await _database.updateBarang(barang.toMap());
      await muatBarang();
    } catch (e) {
      _pesanError = 'Gagal mengubah laporan: $e';
      notifyListeners();
      rethrow;
    }
  }

  // Menghapus laporan
  Future<void> hapusBarang(int id) async {
    try {
      await _database.deleteBarang(id);
      await muatBarang();
    } catch (e) {
      _pesanError = 'Gagal menghapus laporan: $e';
      notifyListeners();
      rethrow;
    }
  }
}
