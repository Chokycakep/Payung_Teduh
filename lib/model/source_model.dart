import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Jangan lupa import intl

//================================//
//     CLASS INDUK (PARENT)       //
//================================//
class Item {
  // Menggunakan public fields, lebih ringkas dan umum di Dart
  String name;
  IconData icon; // Menggunakan tipe data IconData yang lebih spesifik
  String image;
  String desc;
  String spec;
  int harga; // Tipe data harga sudah benar (int)

  // Constructor
  Item(this.name, this.icon, this.image, this.desc, this.spec, this.harga);

  // Getter untuk memformat harga menjadi Rupiah.
  // Logika format terpusat di sini.
  String get formattedHarga {
    final formatRupiah = NumberFormat.currency(
      locale: 'id_ID', 
      symbol: 'Rp ', 
      decimalDigits: 0
    );
    return formatRupiah.format(harga);
  }

  // Method untuk menampilkan detail, sudah menggunakan formattedHarga
  String getDetail() => '$desc\nSpesifikasi: $spec\nHarga: $formattedHarga';
}


//================================//
//      CLASS ANAK (CHILD)        //
//================================//
class VapeItem extends Item {
  String vapeType;

  // Constructor untuk VapeItem
  VapeItem(
    String name,
    IconData icon,
    String image,
    String desc,
    String spec,
    int harga, // Tipe data harga sudah benar (int)
    this.vapeType,
  ) : super(name, icon, image, desc, spec, harga);

  // Meng-override method dari class induk untuk menambahkan info 'Tipe'
  @override
  String getDetail() => 'Tipe: $vapeType\n${super.getDetail()}';
}


//================================//
//        DAFTAR DATA             //
//================================//
final List<Item> items = [
  VapeItem(
    'Vape',
    Icons.smoking_rooms,
    'assets/images/vape.png',
    'Vape MOD HEXOHM.',
    'Power: 200W, Potensio',
    3000000, // Harga sebagai angka (int)
    'Mod',
  ),
  VapeItem(
    'AIO',
    Icons.bolt,
    'assets/images/aio.png',
    'AIO DOT.',
    'Power: 80W',
    1000000, // Harga sebagai angka (int)
    'All In One',
  ),
  Item(
    'Pod',
    Icons.bubble_chart,
    'assets/images/pod.png',
    'Pod simple dan praktis.',
    'Kapasitas: 2ml, Baterai: 1000mAh',
    350000, // Harga sebagai angka (int)
  ),
  Item(
    'Kapas',
    Icons.cloud,
    'assets/images/kapas.png',
    'Kapas Bacon untuk vape.',
    'Isi: 10g, Material: Organik',
    85000, // Harga sebagai angka (int)
  ),
  Item(
    'Baterai',
    Icons.battery_full,
    'assets/images/baterai.png',
    'Baterai Vrk series untuk vape.',
    'Kapasitas: mulai 2500mAh, Tipe: 18650 dan 21700',
    120000, // Harga sebagai angka (int)
  ),
  Item(
    'Liquid',
    Icons.opacity,
    'assets/images/liquid.png',
    'liquid lunar ice cream',
    'kapasitas: 60ml & 30ml Nikotin: 3mg, 6mg, 15mg, dan 30mg',
    120000, // Harga sebagai angka (int)
  ),
  Item(
    'Coil',
    Icons.all_inclusive,
    'assets/images/coil.png',
    'Coil awet dan mudah dipasang.',
    'Ukuran: 2.5mm dan 3mm',
    50000, // Harga sebagai angka (int)
  ),
];