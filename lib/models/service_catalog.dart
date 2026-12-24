import 'package:flutter/material.dart';

class ServiceSubItem {
  final String title;
  final String description;

  const ServiceSubItem({
    required this.title,
    required this.description,
  });
}

class PetServiceItem {
  final String id;
  final String name;
  final String shortDesc;
  final String assetPath;
  final String heroMascotPath;
  final Color cardColor;
  final Color badgeColor;
  final String startingPrice;
  final bool isFavorite;
  final bool usesDateRange;
  final List<String> timeSlots;
  final List<ServiceSubItem> subServices;

  const PetServiceItem({
    required this.id,
    required this.name,
    required this.shortDesc,
    required this.assetPath,
    required this.heroMascotPath,
    required this.cardColor,
    required this.badgeColor,
    required this.startingPrice,
    this.isFavorite = false,
    this.usesDateRange = false,
    this.timeSlots = const ['09.00', '10.00', '11.00', '13.00', '15.00'],
    required this.subServices,
  });
}

class ServiceCatalog {
  ServiceCatalog._();

  static const String logoAsset = 'assets/images/logo_petcare.png';
  static const String foodAsset = 'assets/images/icon_pet_food.png';

  static const Map<String, String> speciesMascots = {
    'Kucing': 'assets/images/maskot_kucing_oranye.png',
    'Anjing': 'assets/images/maskot_anjing.png',
    'Burung': 'assets/images/maskot_burung.png',
    'Lainnya': 'assets/images/maskot_kucing_abu.png',
  };

  static const String healthNote =
      'Pastikan anabul sehat serta bebas kutu atau jamur menular sebelum grooming atau penitipan.';

  static const List<PetServiceItem> services = [
    PetServiceItem(
      id: 'grooming',
      name: 'Grooming',
      shortDesc: 'Perawatan kebersihan & kecantikan',
      assetPath: 'assets/images/icon_grooming.png',
      heroMascotPath: 'assets/images/maskot_kucing_oranye.png',
      cardColor: Color(0xFFFFE5E2),
      badgeColor: Color(0xFFFFB4AC),
      startingPrice: 'Rp50.000',
      isFavorite: true,
      subServices: [
        ServiceSubItem(
          title: 'Mandi Rutin & Mandi Obat',
          description: 'Sampo khusus anti-kutu atau anti-jamur',
        ),
        ServiceSubItem(
          title: 'Potong Kuku & Pembersihan Telinga',
          description: 'Mencegah infeksi dan menjaga kenyamanan',
        ),
        ServiceSubItem(
          title: 'Cukur & Rapikan Bulu',
          description: 'Mengatasi bulu kusut atau styling ringan',
        ),
      ],
    ),
    PetServiceItem(
      id: 'hotel',
      name: 'Pet Hotel & Daycare',
      shortDesc: 'Penitipan harian & menginap aman',
      assetPath: 'assets/images/icon_pet_hotel.png',
      heroMascotPath: 'assets/images/maskot_anjing.png',
      cardColor: Color(0xFFE3F5DF),
      badgeColor: Color(0xFFB7E4B0),
      startingPrice: 'Rp75.000',
      usesDateRange: true,
      timeSlots: ['08.00', '10.00', '13.00', '16.00'],
      subServices: [
        ServiceSubItem(
          title: 'Penitipan Harian (Daycare)',
          description: 'Terawasi selama beberapa jam di siang hari',
        ),
        ServiceSubItem(
          title: 'Penitipan Menginap (Pet Hotel)',
          description: 'Kandang/ruang nyaman dengan jadwal makan rutin',
        ),
      ],
    ),
    PetServiceItem(
      id: 'clinic',
      name: 'Kesehatan & Klinik',
      shortDesc: 'Konsultasi, vaksinasi & tindakan medis',
      assetPath: 'assets/images/icon_klinik_hewan.png',
      heroMascotPath: 'assets/images/maskot_kucing_abu.png',
      cardColor: Color(0xFFE3EEFF),
      badgeColor: Color(0xFFBDD4FF),
      startingPrice: 'Rp65.000',
      subServices: [
        ServiceSubItem(
          title: 'Konsultasi & Pemeriksaan Umum',
          description: 'Cek kondisi saat anabul lemas atau kurang nafsu makan',
        ),
        ServiceSubItem(
          title: 'Vaksinasi & Obat Cacing',
          description: 'Perlindungan rutin untuk mencegah penyakit menular',
        ),
        ServiceSubItem(
          title: 'Sterilisasi & Home Visit',
          description: 'Tindakan medis atau layanan kunjungan ke rumah',
        ),
      ],
    ),
    PetServiceItem(
      id: 'pet_shop',
      name: 'Pet Shop',
      shortDesc: 'Kebutuhan & perlengkapan harian',
      assetPath: 'assets/images/icon_pet_shop.png',
      heroMascotPath: 'assets/images/icon_pet_food.png',
      cardColor: Color(0xFFF3E7FF),
      badgeColor: Color(0xFFD8BFFF),
      startingPrice: 'Rp25.000',
      subServices: [
        ServiceSubItem(
          title: 'Makanan, Camilan & Vitamin',
          description: 'Dry food, wet food, dan suplemen harian',
        ),
        ServiceSubItem(
          title: 'Perlengkapan Anabul',
          description: 'Pasir kucing, kandang, mainan, dan leash',
        ),
      ],
    ),
    PetServiceItem(
      id: 'pet_taxi',
      name: 'Pet Taxi',
      shortDesc: 'Antar-jemput aman ke lokasi',
      assetPath: 'assets/images/icon_pet_taxi.png',
      heroMascotPath: 'assets/images/maskot_anjing.png',
      cardColor: Color(0xFFFFF3D6),
      badgeColor: Color(0xFFFFDF9E),
      startingPrice: 'Rp30.000',
      subServices: [
        ServiceSubItem(
          title: 'Antar-Jemput (Pet Taxi)',
          description: 'Penjemputan dari rumah ke klinik, salon, atau hotel',
        ),
      ],
    ),
    PetServiceItem(
      id: 'extra',
      name: 'Training & Titip Singkat',
      shortDesc: 'Dog walking, latihan & carrier',
      assetPath: 'assets/images/icon_pet_carrier.png',
      heroMascotPath: 'assets/images/maskot_burung.png',
      cardColor: Color(0xFFE7F7F2),
      badgeColor: Color(0xFFB8E8D8),
      startingPrice: 'Rp40.000',
      subServices: [
        ServiceSubItem(
          title: 'Pelatihan Dasar & Dog Walking',
          description: 'Latihan kepatuhan dasar dan jalan sore terpantau',
        ),
        ServiceSubItem(
          title: 'Titip Singkat (1 Jam / Carrier)',
          description: 'Pengawasan cepat saat ada keperluan mendadak',
        ),
      ],
    ),
  ];

  static PetServiceItem byCategory(String category) {
    final lower = category.toLowerCase();
    for (final item in services) {
      if (lower.contains(item.id.replaceAll('_', ' ')) ||
          lower.contains(item.name.toLowerCase().split(' ').first)) {
        return item;
      }
    }
    return services.first;
  }

  static String mascotForSpecies(String species) {
    return speciesMascots[species] ?? speciesMascots['Lainnya']!;
  }
}