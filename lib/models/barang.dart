
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

class Barang {
  final int? id;
  final String nama;
  final String kategori;
  final String lokasi;
  final String jenis;
  final String deskripsi;
  final String kontak;
  final String tanggal;
  final String status;
  final IconData icon;
  final Uint8List? foto;

  Barang({
    this.id,
    required this.nama,
    required this.kategori,
    required this.lokasi,
    required this.jenis,
    required this.deskripsi,
    required this.kontak,
    required this.tanggal,
    this.status = 'Aktif',
    this.icon = Icons.inventory_2,
    this.foto,
  });

  factory Barang.fromMap(Map<String, dynamic> map) {
    final iconDariDatabase = map['icon'];
    final codePoint = map['iconCodePoint'] as int?;

    IconData icon = iconDariDatabase is IconData
        ? iconDariDatabase
        : Icons.inventory_2;

    if (iconDariDatabase is! IconData) {
      if (codePoint == Icons.wallet.codePoint) {
        icon = Icons.wallet;
      } else if (codePoint == Icons.water_drop.codePoint) {
        icon = Icons.water_drop;
      } else if (codePoint == Icons.laptop.codePoint) {
        icon = Icons.laptop;
      } else if (codePoint == Icons.key.codePoint) {
        icon = Icons.key;
      }
    }

    final dataFoto = map['foto'];

    return Barang(
      id: map['id'] as int?,
      nama: map['nama'] ?? '',
      kategori: map['kategori'] ?? '',
      lokasi: map['lokasi'] ?? '',
      jenis: map['jenis'] ?? '',
      deskripsi: map['deskripsi'] ?? '',
      kontak: map['kontak'] ?? '',
      tanggal: map['tanggal'] ?? '',
      status: map['status'] ?? 'Aktif',
      icon: icon,
      foto: dataFoto == null
          ? null
          : Uint8List.fromList(List<int>.from(dataFoto)),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'nama': nama,
      'kategori': kategori,
      'lokasi': lokasi,
      'jenis': jenis,
      'deskripsi': deskripsi,
      'kontak': kontak,
      'tanggal': tanggal,
      'status': status,
      'iconCodePoint': icon.codePoint,
      'foto': foto,
    };
  }
}