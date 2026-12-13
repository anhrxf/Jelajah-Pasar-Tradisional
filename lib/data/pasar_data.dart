import '../models/forum_post.dart';
import '../models/pasar.dart';

const initialPasarList = <Pasar>[
  Pasar(
    id: 'pasar_1',
    name: 'Pasar 16 Ilir',
    location: 'Ilir Timur I, Palembang',
    city: 'Palembang',
    operationalHours: '05.00 - 17.00 WIB',
    history:
        'Pasar 16 Ilir berkembang sebagai pusat perdagangan bersejarah di tepian Sungai Musi dan kawasan Jembatan Ampera.',
    activities:
        'Jelajahi lorong pasar, berburu bahan pangan, dan mencicipi kuliner khas Palembang.',
    specialties: ['Pempek', 'Kemplang', 'Songket'],
    imageUrl: 'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4',
    galleryUrls: [
      'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4',
      'https://images.unsplash.com/photo-1555529669-e69e7aa0ba9a',
    ],
    mapsQuery: 'Pasar 16 Ilir, Palembang',
  ),
  Pasar(
    id: 'pasar_2',
    name: 'Pasar Cinde',
    location: 'Ilir Timur I, Palembang',
    city: 'Palembang',
    operationalHours: '06.00 - 17.00 WIB',
    history:
        'Pasar Cinde merupakan pasar lama Palembang yang dikenal dengan aktivitas perdagangan harian dan nilai sejarahnya.',
    activities:
        'Menelusuri kios kebutuhan sehari-hari dan menemukan jajanan lokal.',
    specialties: ['Kue tradisional', 'Buah lokal', 'Bumbu dapur'],
    imageUrl: 'https://images.unsplash.com/photo-1533900298318-6b8da08a523e',
    galleryUrls: [
      'https://images.unsplash.com/photo-1533900298318-6b8da08a523e',
      'https://images.unsplash.com/photo-1542838132-92c53300491e',
    ],
    mapsQuery: 'Pasar Cinde, Palembang',
  ),
  Pasar(
    id: 'pasar_3',
    name: 'Pasar Sekip Ujung',
    location: 'Sekip, Kemuning, Palembang',
    city: 'Palembang',
    operationalHours: '05.00 - 16.00 WIB',
    history:
        'Pasar lingkungan yang menjadi pusat belanja warga Sekip dan sekitarnya.',
    activities:
        'Berbelanja bahan segar pada pagi hari dan berinteraksi dengan pedagang setempat.',
    specialties: ['Sayur segar', 'Ikan sungai', 'Jajanan pasar'],
    imageUrl: 'https://images.unsplash.com/photo-1542838132-92c53300491e',
    galleryUrls: [
      'https://images.unsplash.com/photo-1542838132-92c53300491e',
      'https://images.unsplash.com/photo-1543168256-418811576931',
    ],
    mapsQuery: 'Pasar Sekip Ujung, Palembang',
  ),
  Pasar(
    id: 'pasar_4',
    name: 'Pasar Beringharjo',
    location: 'Kawasan Malioboro, Yogyakarta',
    city: 'Yogyakarta',
    operationalHours: '08.00 - 17.00 WIB',
    history:
        'Beringharjo telah menjadi pusat perdagangan Yogyakarta sejak awal perkembangan kawasan Malioboro.',
    activities:
        'Berburu batik, mencicipi jajanan, dan menjelajahi lorong pasar bersejarah.',
    specialties: ['Batik', 'Jadah tempe', 'Jamu'],
    imageUrl: 'https://images.unsplash.com/photo-1561715276-a2d087060f1d',
    galleryUrls: [
      'https://images.unsplash.com/photo-1561715276-a2d087060f1d',
      'https://images.unsplash.com/photo-1601924994987-69e26d50dc26',
    ],
    mapsQuery: 'Pasar Beringharjo, Yogyakarta',
  ),
  Pasar(
    id: 'pasar_5',
    name: 'Pasar Klewer',
    location: 'Kedung Lumbu, Pasar Kliwon, Surakarta',
    city: 'Solo',
    operationalHours: '08.00 - 17.00 WIB',
    history:
        'Pasar Klewer dikenal sebagai pusat perdagangan tekstil dan batik yang tumbuh bersama sejarah Kota Solo.',
    activities:
        'Melihat koleksi batik, mencari kain, dan menikmati kuliner khas Solo.',
    specialties: ['Batik Solo', 'Kain tradisional', 'Serabi'],
    imageUrl: 'https://images.unsplash.com/photo-1601924994987-69e26d50dc26',
    galleryUrls: [
      'https://images.unsplash.com/photo-1601924994987-69e26d50dc26',
      'https://images.unsplash.com/photo-1584917865442-de89df76afd3',
    ],
    mapsQuery: 'Pasar Klewer, Solo',
  ),
  Pasar(
    id: 'pasar_6',
    name: 'Pasar Terapung Lok Baintan',
    location: 'Sungai Martapura, Banjar, Kalimantan Selatan',
    city: 'Banjarmasin',
    operationalHours: '06.00 - 09.00 WITA',
    history:
        'Tradisi pasar terapung Lok Baintan tumbuh dari kehidupan masyarakat sungai di kawasan Banjar.',
    activities:
        'Menyusuri sungai dengan perahu dan menyaksikan transaksi tradisional di atas jukung.',
    specialties: ['Buah lokal', 'Kue tradisional Banjar', 'Hasil kebun'],
    imageUrl: 'https://images.unsplash.com/photo-1500375592092-40eb2168fd21',
    galleryUrls: [
      'https://images.unsplash.com/photo-1500375592092-40eb2168fd21',
      'https://images.unsplash.com/photo-1500375592092-40eb2168fd21',
    ],
    mapsQuery: 'Pasar Terapung Lok Baintan, Kalimantan Selatan',
  ),
  Pasar(
    id: 'pasar_7',
    name: 'Pasar Baru',
    location: 'Kecamatan Andir, Bandung',
    city: 'Bandung',
    operationalHours: '08.00 - 17.00 WIB',
    history:
        'Pasar Baru Bandung memiliki jejak perdagangan panjang dan menjadi tujuan belanja warga maupun wisatawan.',
    activities:
        'Berburu tekstil dan pakaian, berkeliling pusat perdagangan, serta mencicipi kuliner Bandung.',
    specialties: ['Tekstil', 'Pakaian', 'Kudapan Sunda'],
    imageUrl: 'https://images.unsplash.com/photo-1481437156560-320f2526a4c7',
    galleryUrls: [
      'https://images.unsplash.com/photo-1481437156560-320f2526a4c7',
      'https://images.unsplash.com/photo-1555529669-e69e7aa0ba9a',
    ],
    mapsQuery: 'Pasar Baru Trade Center, Bandung',
  ),
  Pasar(
    id: 'pasar_8',
    name: 'Pasar Seni Sukawati',
    location: 'Gianyar, Bali',
    city: 'Bali',
    operationalHours: '06.00 - 18.00 WITA',
    history:
        'Pasar Seni Sukawati menjadi tempat perdagangan karya seni dan kerajinan yang berkembang dari tradisi Bali.',
    activities:
        'Melihat karya perajin, mencari cendera mata, dan mengenal seni lokal Bali.',
    specialties: ['Lukisan', 'Kain Bali', 'Kerajinan tangan'],
    imageUrl: 'https://images.unsplash.com/photo-1537996194471-e657df975ab4',
    galleryUrls: [
      'https://images.unsplash.com/photo-1537996194471-e657df975ab4',
      'https://images.unsplash.com/photo-1577717903315-1691ae25ab3f',
    ],
    mapsQuery: 'Pasar Seni Sukawati, Gianyar, Bali',
  ),
];

const initialForumPostList = <ForumPost>[
  ForumPost(
    id: 'post_1',
    pasarId: 'pasar_1',
    userId: 'demo_user1',
    authorName: 'Budi Santoso',
    category: 'Info Harga',
    content:
        'Harga pempek lenjer ukuran kecil di sekitar pasar biasanya mulai Rp3.000 per buah. Harga bisa berubah mengikuti ukuran dan bahan.',
    createdAt: '2026-11-18T08:30:00.000',
  ),
  ForumPost(
    id: 'post_2',
    pasarId: 'pasar_1',
    userId: 'demo_user1',
    authorName: 'Budi Santoso',
    category: 'Tips Berkunjung',
    content:
        'Datang pagi sebelum pukul 08.00 agar lebih nyaman menyusuri lorong dan pilihan bahan segar masih lengkap.',
    createdAt: '2026-11-19T07:15:00.000',
  ),
  ForumPost(
    id: 'post_3',
    pasarId: 'pasar_2',
    userId: 'warga_palembang',
    authorName: 'Rina Amelia',
    category: 'Rekomendasi Kuliner',
    content:
        'Coba kue tradisional dan jajanan lokal di area dalam pasar. Banyak pilihan untuk sarapan ringan.',
    createdAt: '2026-11-20T09:00:00.000',
  ),
  ForumPost(
    id: 'post_4',
    pasarId: 'pasar_3',
    userId: 'pengunjung_sekip',
    authorName: 'Dimas Pratama',
    category: 'Suasana & Jam Ramai',
    content:
        'Pasar paling ramai sekitar pukul 06.00 sampai 08.00, terutama di lorong sayur dan ikan.',
    createdAt: '2026-11-21T06:45:00.000',
  ),
  ForumPost(
    id: 'post_5',
    pasarId: 'pasar_4',
    userId: 'jelajah_jogja',
    authorName: 'Nadia Putri',
    category: 'Tips Berkunjung',
    content:
        'Pasar berada dekat Malioboro. Gunakan alas kaki nyaman karena lorong dan area belanja cukup luas.',
    createdAt: '2026-11-22T10:20:00.000',
  ),
  ForumPost(
    id: 'post_6',
    pasarId: 'pasar_4',
    userId: 'jelajah_jogja2',
    authorName: 'Arif Nugroho',
    category: 'Info Harga',
    content:
        'Harga batik sangat bervariasi menurut bahan dan proses pembuatan. Bandingkan beberapa kios sebelum memilih.',
    createdAt: '2026-11-23T11:10:00.000',
  ),
  ForumPost(
    id: 'post_7',
    pasarId: 'pasar_5',
    userId: 'solo_wisata',
    authorName: 'Maya Kusuma',
    category: 'Rekomendasi Kuliner',
    content:
        'Sempatkan mencicipi serabi Solo di sekitar area pasar setelah berkeliling melihat koleksi batik.',
    createdAt: '2026-11-24T12:05:00.000',
  ),
  ForumPost(
    id: 'post_8',
    pasarId: 'pasar_5',
    userId: 'batik_solo',
    authorName: 'Agus Setiawan',
    category: 'Suasana & Jam Ramai',
    content:
        'Akhir pekan dan menjelang hari raya biasanya lebih padat. Datang pada hari kerja jika ingin suasana lebih lengang.',
    createdAt: '2026-11-25T13:40:00.000',
  ),
  ForumPost(
    id: 'post_9',
    pasarId: 'pasar_6',
    userId: 'banua_info',
    authorName: 'Sari Rahmah',
    category: 'Tips Berkunjung',
    content:
        'Datang saat matahari terbit dan siapkan uang tunai kecil. Aktivitas pasar terapung berlangsung pada pagi hari.',
    createdAt: '2026-11-26T06:10:00.000',
  ),
  ForumPost(
    id: 'post_10',
    pasarId: 'pasar_7',
    userId: 'bandung_jalan',
    authorName: 'Fajar Ramadhan',
    category: 'Info Harga',
    content:
        'Harga kain berbeda menurut jenis bahan dan panjang potongan. Tanyakan satuan harga sebelum membeli.',
    createdAt: '2026-11-27T14:25:00.000',
  ),
  ForumPost(
    id: 'post_11',
    pasarId: 'pasar_8',
    userId: 'bali_berbagi',
    authorName: 'Komang Ayu',
    category: 'Rekomendasi Kuliner',
    content:
        'Setelah melihat kerajinan, cari jajanan tradisional Bali di sekitar pasar untuk melengkapi kunjungan.',
    createdAt: '2026-11-28T15:00:00.000',
  ),
  ForumPost(
    id: 'post_12',
    pasarId: 'pasar_8',
    userId: 'jalan_bali',
    authorName: 'Wayan Satria',
    category: 'Suasana & Jam Ramai',
    content:
        'Menjelang siang kunjungan wisatawan mulai meningkat. Pagi hari lebih leluasa untuk berkeliling.',
    createdAt: '2026-11-29T08:45:00.000',
  ),
];
