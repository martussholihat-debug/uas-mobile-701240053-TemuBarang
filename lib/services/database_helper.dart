
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  DatabaseHelper._privateConstructor();

  static final DatabaseHelper instance =
      DatabaseHelper._privateConstructor();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasePath = await getDatabasesPath();
    final pathDatabase = join(databasePath, 'temu_barang.db');

    return await openDatabase(
      pathDatabase,
      version: 2,
      onCreate: _createDatabase,
      onUpgrade: _onUpgrade,
    );
  }

  // Membuat tabel untuk instalasi baru.
  Future<void> _createDatabase(
    Database db,
    int version,
  ) async {
    await db.execute('''
      CREATE TABLE barang (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        kategori TEXT,
        lokasi TEXT,
        jenis TEXT,
        deskripsi TEXT,
        kontak TEXT,
        tanggal TEXT,
        status TEXT NOT NULL DEFAULT 'Aktif',
        iconCodePoint INTEGER,
        foto BLOB
      )
    ''');
  }

  // Memperbarui database lama tanpa menghapus data.
  Future<void> _onUpgrade(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await db.execute('''
        ALTER TABLE barang
        ADD COLUMN status TEXT NOT NULL DEFAULT 'Aktif'
      ''');
    }
  }

  // Mengubah data aplikasi menjadi data SQLite.
  Map<String, dynamic> _toDatabaseMap(
    Map<String, dynamic> data,
  ) {
    final hasil = Map<String, dynamic>.from(data);

    final icon = hasil.remove('icon');

    if (icon is IconData) {
      hasil['iconCodePoint'] = icon.codePoint;
    }

    hasil.remove('id');

    return hasil;
  }

  // Mengubah data SQLite menjadi data aplikasi.
  Map<String, dynamic> _fromDatabaseMap(
    Map<String, dynamic> data,
  ) {
    final hasil = Map<String, dynamic>.from(data);

    final iconCodePoint = hasil.remove('iconCodePoint');
    final codePoint = iconCodePoint as int?;

    if (codePoint == Icons.wallet.codePoint) {
      hasil['icon'] = Icons.wallet;
    } else if (codePoint == Icons.water_drop.codePoint) {
      hasil['icon'] = Icons.water_drop;
    } else if (codePoint == Icons.laptop.codePoint) {
      hasil['icon'] = Icons.laptop;
    } else if (codePoint == Icons.key.codePoint) {
      hasil['icon'] = Icons.key;
    } else {
      hasil['icon'] = Icons.inventory_2;
    }

    if (hasil['foto'] != null) {
      hasil['foto'] = Uint8List.fromList(
        (hasil['foto'] as List<int>),
      );
    }

    hasil['status'] ??= 'Aktif';

    return hasil;
  }

  // Menambahkan laporan.
  Future<int> insertBarang(
    Map<String, dynamic> data,
  ) async {
    final db = await database;

    return await db.insert(
      'barang',
      _toDatabaseMap(data),
    );
  }

  // Mengambil seluruh laporan.
  Future<List<Map<String, dynamic>>> getAllBarang() async {
    final db = await database;

    final hasil = await db.query(
      'barang',
      orderBy: 'id DESC',
    );

    return hasil.map(_fromDatabaseMap).toList();
  }

  // Mengubah laporan.
  Future<int> updateBarang(
    Map<String, dynamic> data,
  ) async {
    final db = await database;
    final id = data['id'];

    if (id == null) {
      throw Exception('ID laporan tidak ditemukan.');
    }

    return await db.update(
      'barang',
      _toDatabaseMap(data),
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Menghapus laporan.
  Future<int> deleteBarang(int id) async {
    final db = await database;

    return await db.delete(
      'barang',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}