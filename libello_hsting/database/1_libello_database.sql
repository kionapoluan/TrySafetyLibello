-- phpMyAdmin SQL Dump
-- version 5.2.2
-- https://www.phpmyadmin.net/
--
-- Libello Library — database lengkap v32 (+tabel user_notifications; sebelumnya v25 (sudah termasuk kolom buku.sinopsis + contoh sinopsis))
-- Diperbarui v25: sinopsis dipindah ke CREATE TABLE buku (tidak lagi ALTER di akhir file), trigger sync_users_to_anggota
--                 memakai INSERT IGNORE agar register tidak gagal kalau anggota sudah ada.
-- CARA PAKAI (hosting): pilih database kosong di phpMyAdmin lalu Import file ini. Versi tanpa CREATE DATABASE/USE.
-- (asli: import ke database KOSONG (hapus/drop database `libello` lama dulu kalau mau mulai bersih).
-- Host: localhost:3306
-- Generation Time: Apr 21, 2026 at 10:42 AM
-- Diperbarui v22: tabel pets (hewan peliharaan di ruang tamu), collation dibuat kompatibel MariaDB/XAMPP, CREATE DATABASE otomatis
-- Diperbarui v21: tabel room_layout (dashboard ruang tamu)
-- Diperbarui v20: gosend_return (kurir dipesan user, tanpa tunai) + perbaikan reviews + backfill sudah_dibaca
-- Server version: 8.0.45
-- PHP Version: 8.3.28

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `libello`  (sama dengan DB_NAME di .env.php)
--

-- --------------------------------------------------------

--
-- Table structure for table `anggota`
--

CREATE TABLE `anggota` (
  `id` int NOT NULL,
  `nama` varchar(100) COLLATE utf8mb4_general_ci NOT NULL,
  `email` varchar(100) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `no_hp` varchar(20) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `username` varchar(50) COLLATE utf8mb4_general_ci NOT NULL,
  `password` varchar(255) COLLATE utf8mb4_general_ci NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `anggota`
--

INSERT INTO `anggota` (`id`, `nama`, `email`, `no_hp`, `username`, `password`) VALUES
(1, 'Andi Saputra', 'andi@gmail.com', '081234567890', 'andi', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi'),
(2, 'Siti Rahayu', 'siti@gmail.com', '089876543210', 'siti', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi'),
(3, 'Asep pisan', NULL, '082294817127', 'asep_pisan', '$2y$10$yMFF1au3BOW/A/XvKcxFAOjJnoQgxvaLRZWGTHhgWTdgWU2kbWfn.'),
(4, 'bayu anggara', NULL, '0811664384', 'bayu', '$2y$10$C4cR/zy7wPfvI0GcNyVOfuKgTvA5KI4KqrBJEOaaJPT.eXR3C6/Ne'),
(5, 'eren yeager', NULL, '08214347', 'eren_yeager', '$2y$10$oYjM/TyffvVhaRmMoPgTNOH8Bf.mDCsMyqrcN/ypuu0x3TGIwroZS'),
(6, 'santi ohm', NULL, '08214347', 'santi', '$2y$10$1UqBsUlrtB/UWYuCxTPjEOxVnGOAcGqBU71yIGK0gM.sf.Q5uSdiy'),
(7, 'sinta ohm', NULL, '08214347', 'sinta', '$2y$10$TMUyQFPUNNTzJPY9HgEeEO/zVC2C1X9CSmYqyJeJ0cukAidV1YCUG');

-- --------------------------------------------------------

--
-- Table structure for table `announcements`
--

CREATE TABLE `announcements` (
  `id` int NOT NULL,
  `judul` varchar(200) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `isi` text COLLATE utf8mb4_general_ci,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `reminder_date` date DEFAULT NULL,
  `anggota_id` int DEFAULT NULL,
  `foto` varchar(255) COLLATE utf8mb4_general_ci DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `announcements`
--

INSERT INTO `announcements` (`id`, `judul`, `isi`, `created_at`, `reminder_date`, `anggota_id`, `foto`) VALUES
(1, 'Pepustakaan libur', 'libur perpustaakn dari tanggal 20-30', '2026-04-09 14:11:25', NULL, NULL, NULL),
(2, 'perpustakaan libur', 'kembali bukaaaaaaaaa', '2026-04-10 12:07:12', NULL, NULL, 'uploads/announcements/ann_1775822832_427.png');

-- --------------------------------------------------------

--
-- Table structure for table `announcement_reads`
--

CREATE TABLE `announcement_reads` (
  `id` int NOT NULL,
  `anggota_id` int NOT NULL,
  `announcement_id` int NOT NULL,
  `read_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `ann_read_log`
--

CREATE TABLE `ann_read_log` (
  `id` int NOT NULL,
  `user_id` int NOT NULL,
  `announcement_id` int NOT NULL,
  `read_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `ann_read_log`
--

INSERT INTO `ann_read_log` (`id`, `user_id`, `announcement_id`, `read_at`) VALUES
(1, 5, 2, '2026-04-10 12:09:53'),
(2, 5, 1, '2026-04-10 12:09:53'),
(3, 4, 2, '2026-04-10 12:12:39'),
(4, 4, 1, '2026-04-10 12:12:39');

-- --------------------------------------------------------

--
-- Table structure for table `buku`
--

CREATE TABLE `buku` (
  `id` int NOT NULL,
  `judul` varchar(200) COLLATE utf8mb4_general_ci NOT NULL,
  `pengarang` varchar(100) COLLATE utf8mb4_general_ci NOT NULL,
  `tahun` int DEFAULT NULL,
  `stok` int DEFAULT '1',
  `kategori_id` int DEFAULT NULL,
  `cover_image` varchar(255) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `sinopsis` text COLLATE utf8mb4_general_ci
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `buku`
--

INSERT INTO `buku` (`id`, `judul`, `pengarang`, `tahun`, `stok`, `kategori_id`, `cover_image`) VALUES
(8, 'Bumi', 'Tere Liye', 2014, 0, 1, 'cover_1775695098_594.jpg'),
(9, 'Keajaiban Toko Kelontong Namiya', 'Keigo Higashino', 2012, 0, 1, 'cover_1775695107_661.jpg'),
(10, 'Harry Potter and the Sorcerer\'s Stone', 'J.K. Rowling', 2001, 1, 1, 'cover_1775695116_943.jpg'),
(11, 'Supernova', 'Dee Lestari', 2001, 0, 1, 'cover_1775695133_184.jpg'),
(12, 'Tiga Dalam Kayu', 'Ziggy Zezsyazeoviennazabrizkie', 2022, 1, 1, 'cover_1775695154_763.jpg'),
(13, 'The Poppy War', 'R.F. Kuang', 2018, 1, 1, 'cover_1775695161_571.jpg'),
(14, 'Melangkah', 'J.S. Khairen', 2020, 0, 1, 'cover_1775695170_496.jpg'),
(15, 'The Paper Magician', 'Charlie N. Holmberg', 2014, 1, 1, 'cover_1775695179_853.jpg'),
(16, 'The Shark Caller: Sang Pemanggil Hiu', 'Zillah Bethell', 2022, 1, 1, 'cover_1775695187_399.jpg'),
(17, 'Solo Leveling', 'Chugong', 2016, 0, 1, 'cover_1775695196_967.jpg'),
(19, 'UTBK 2026', 'Airlangga', 2026, 0, 2, 'cover_1775694208_487.jpg'),
(20, 'Tes CPNS 2026', 'Kompas Ilmu', 2026, 0, 2, 'cover_1775694176_474.jpg'),
(21, 'B.J.Habibie Si Jenius', 'Situmorang, Jonar T.H., 1971- Muhammad Ali Fakih', 2017, 0, 2, 'cover_1775694163_251.jpg'),
(22, 'Animal Farm', 'George Orwell', 1945, 0, 2, 'cover_1775694152_685.jpg'),
(23, 'Educated', 'Tara Westover', 2018, 1, 2, 'cover_1775694143_100.jpg'),
(24, 'Loving the Wounded Soul', 'Regis Machdy', 2019, 1, 2, 'cover_1775694135_255.jpg'),
(25, 'The Power Of Habit', 'Charles Duhigg', 2012, 1, 2, 'cover_1775694123_792.jpg'),
(26, 'Lucunya Prabowo', 'Ahmad Subagya &  Sunano', 2023, 0, 2, 'cover_1775694110_525.jpg'),
(27, 'Esiklopedia Tubuh Manusia', 'Steve Parker', 2009, 1, 2, 'cover_1775694095_851.jpg'),
(28, 'Bocoran Pertanyaan Alam Kubur', 'M. Syafi\'i Masykur', 2015, 0, 2, 'cover_1775694080_182.jpeg'),
(29, 'Ronggeng Dukuh Paruk', 'Ahmad Tohari', 1982, 1, 3, 'cover_1775693994_338.jpg'),
(30, 'Entrok', 'Okky Madasari', 2010, 1, 3, 'cover_1775694004_159.jpg'),
(31, 'Laut Bercerita', 'Leila S. Chudori', 2017, 1, 3, 'cover_1775694009_335.jpg'),
(32, 'Madilog', 'Iljas Hussein', 1942, 1, 3, 'cover_1775694017_530.jpeg'),
(33, 'Max Haveeler', 'Multatuli', 1860, 1, 3, 'cover_1775693961_993.jpeg'),
(34, 'Cantik Itu Luka', 'Eka Kurniawan', 2002, 1, 3, 'cover_1775693938_403.jpg'),
(35, 'Gadis Kretek', 'Ratih Kumala', 2012, 1, 3, 'cover_1775694035_129.jpg'),
(36, 'Pulang', 'Leila S. Chudori', 2012, 1, 3, 'cover_1775694040_844.jpg'),
(37, 'Bumi Manusia', 'Pramoedya Ananta Toer', 1980, 1, 3, 'cover_1775693927_564.jpg'),
(38, 'Sejarah Dunia Yang Di Sembuyikan', 'Jonathan Black', 2007, 1, 3, 'cover_1775694027_234.jpeg'),
(39, 'I Want to Die but I Want to Eat Tteokpokki', 'Baek Se Hee', 2018, 1, 4, 'cover_1775695084_288.jpeg'),
(40, 'Seni Bersikap Bodo Amat', 'Mark Manson', 2018, 1, 4, 'cover_1775695065_854.jpeg'),
(41, 'Filosofi Teras', 'Henry Manampiring', 2018, 1, 4, 'cover_1775695046_202.jpg'),
(42, 'The Psychology of Money', 'Morgan Housel', 2020, 1, 4, 'cover_1775695033_891.jpg'),
(43, 'The Let Them Theory', 'Mel Robbins', 2024, 1, 4, 'cover_1775695017_588.jpg'),
(44, 'The Alpha Girl\'s Guide', 'Henry Manampiring', 2015, 1, 4, 'cover_1775695010_341.jpg'),
(45, 'The Power', 'Rhonda Byrne', 2010, 1, 4, 'cover_1775695002_706.jpeg'),
(46, 'Bicara Itu Ada Seninya', 'Oh Su Hyang', 2018, 1, 4, 'cover_1775694990_780.jpg'),
(47, 'Maaf Tuhan Aku Hampir Menyerah', 'Alfialghazi', 2020, 1, 4, 'cover_1775694981_406.jpg'),
(48, 'Atomic Habits', 'James Clear', 2019, 1, 4, 'cover_1775694966_382.jpeg'),
(49, 'The Architecture of Love', 'Ika Natassa', 2016, 1, 7, 'cover_1775694950_248.jpg'),
(50, 'Aroma Karsa', 'Dee Lestari', 2018, 1, 7, 'cover_1775694934_531.jpg'),
(51, 'Hujan', 'Tere Liye', 2016, 1, 7, 'cover_1775694922_825.jpg'),
(52, 'Alster Lake', 'Auryn Vientania', 2021, 1, 7, 'cover_1775694927_163.jpg'),
(53, 'Dikta & Hukum', 'Dhian Farah', 2021, 1, 7, 'cover_1775694916_656.jpg'),
(54, 'Hello Cello', 'Nadia Ristivani', 2022, 1, 7, 'cover_1775694909_399.jpg'),
(55, 'Malioboro at Midnigh', 'Skysphire', 2023, 1, 7, 'cover_1775694902_272.jpg'),
(56, 'Dilan: Dia adalah Dilanku Tahun 1990', 'Pidi Baiq', 2016, 1, 7, 'cover_1775694895_929.jpg'),
(57, 'IPA & IPS', 'Putri Azzahra Haryanto', 2017, 1, 7, 'cover_1775694887_441.jpg'),
(58, 'Hello', 'Tere Liye', 2023, 1, 7, 'cover_1775694880_807.jpg'),
(59, 'Teka - Teki Rumah Aneh', 'Uketsu', 2023, 1, 8, 'cover_1775694865_891.jpg'),
(60, 'Confessions', 'Minato Kanae', 2008, 1, 8, 'cover_1775694848_930.jpg'),
(61, 'Pembunuhan di Nihonbashi', 'Keigo Higashino', 2023, 1, 8, 'cover_1775694840_930.jpg'),
(62, 'The Devotion of Suspect X', 'Keigo Higashino', 2005, 1, 8, 'cover_1775694830_113.jpg'),
(63, 'Petaka Keluarga Inugami', 'Seishi Yokomizo', 2024, 1, 8, 'cover_1775694823_123.jpg'),
(64, 'Kasus Pembunuhan Honjin', 'Seishi Yokomizo', 1946, 1, 8, 'cover_1775694816_346.jpg'),
(65, 'The Woman In Cabin 10', 'Ruth Ware', 2016, 1, 8, 'cover_1775694807_117.jpg'),
(66, 'Masquerade Hotel', 'Keigo Higashino', 2024, 1, 8, 'cover_1775694799_791.jpg'),
(67, 'A Good Girl\'s Guide to Murder', 'Holly Jackson', 2019, 1, 8, 'cover_1775694789_604.jpg'),
(68, 'The Tokyo Zodiac Murders', 'Soji Shimada', 1981, 1, 8, 'cover_1775694780_738.jpg'),
(71, 'Danur', 'Risa Saraswati', 2012, 1, 9, 'cover_1775695234_842.jpg'),
(72, 'Kisah Tanah Jawa', 'Mada Zidan (Mbah KJ), Bonaventura D. Genta, dan Hari Hao (Om Hao)', 2018, 1, 9, 'cover_1775695311_641.jpg'),
(73, 'Sewu Dino', 'Simpleman', 2020, 1, 9, 'cover_1775695351_701.jpg'),
(74, 'Perjamuan Arwah', 'Wicak Hidayat', 2023, 1, 9, 'cover_1775695393_494.jpg'),
(75, 'Di Tanah Berhala', 'Tessia', 2024, 1, 9, 'cover_1775695454_910.png'),
(76, 'Setan - Setan Menggugat', 'tim Kisah Tanah Jawa', 2022, 1, 9, 'cover_1775695498_284.jpg'),
(77, 'Wingit', 'Sara Wijayanto', 2020, 1, 9, 'cover_1775695532_756.jpg'),
(78, 'Hilang Dalam Dekapan', 'Fajar Aditya dan tim RJL 5', 2022, 1, 9, 'cover_1775695577_129.jpg'),
(79, 'Tentang Suatu Tempat di Wilayah Kinki', 'Sesuji', 2005, 1, 9, 'cover_1775695649_193.png'),
(80, 'Gong Nya Gandrung', 'Sekar Ayu Asmara', 2020, 1, 9, 'cover_1775695702_996.jpg'),
(81, 'Malam Seribu Jahanam', 'Intan Paramaditha', 2023, 1, 9, 'cover_1775695757_771.jpg'),
(82, 'Jurnal Risa: Teror Liburan Sekolah', 'Risa Saraswati', 2020, 1, 9, 'cover_1775695823_716.jpg'),
(83, 'Bedebah Di Ujung Tanduk', 'Tere Liye', 2021, 1, 10, 'cover_1775695917_881.jpg'),
(84, 'Pulang - Pergi', 'Tere Liye', 2021, 1, 10, 'cover_1775695945_645.jpg'),
(85, 'Pulang', 'Tere Liye', 2015, 1, 10, 'cover_1775695969_694.jpg'),
(86, 'Pergi', 'Tere Liye', 2018, 1, 10, 'cover_1775695983_727.jpg'),
(87, 'Negri Di Ujung Tanduk', 'Tere Liye', 2013, 1, 10, 'cover_1775696018_556.jpg'),
(88, 'Negri Para Bedebah', 'Tere Liye', 2012, 1, 10, 'cover_1775696052_974.jpg'),
(89, 'Sang Eksekutor', 'Tere Liye', 2026, 0, 10, 'cover_1775696093_835.jpeg'),
(90, 'Bandit - Bandit Berkelas', 'Tere Liye', 2024, 1, 10, 'cover_1775696126_931.jpg'),
(91, 'Rahasia Meede: Misteri Harta Karun VOC', 'E.S. Ito', 2007, 1, 10, 'cover_1775696176_977.jpg'),
(92, 'Negri Lima Menara', 'Ahmad Fuadi', 2009, 1, 10, 'cover_1775696208_745.jpg'),
(93, 'The Lord of the Rings', 'J.R.R. Tolkien', 1954, 1, 11, 'cover_1775696339_414.jpg'),
(94, 'The Magic Library', 'Jostein Gaarder dan Klaus Hagerup', 2016, 1, 11, 'cover_1775696381_170.jpg'),
(95, 'A Place Called Perfect', 'Helena Duggan', 2017, 1, 11, 'cover_1775696421_530.jpg'),
(96, 'Caraval', 'Stephanie Garber', 2017, 1, 11, 'cover_1775696458_667.jpg'),
(97, 'If You Could See the Sun', 'Ann Liang', 2022, 1, 11, 'cover_1775696504_487.jpg'),
(98, 'Legendary', 'Stephanie Garber', 2018, 1, 11, 'cover_1775696551_168.jpg'),
(99, 'Dallergut: Toko Penjual Mimpi', 'Lee Miye', 2021, 1, 11, 'cover_1775696616_562.jpg'),
(100, 'The Chronicles of Narnia', 'C.S. Lewis', 1950, 1, 11, 'cover_1775696676_463.jpg'),
(101, 'Peter Pan', 'J.M. Barrie', 1911, 1, 11, 'cover_1775696710_757.jpg'),
(102, 'Wicked', 'Gregory Maguire', 1995, 1, 11, 'cover_1775696742_533.jpg'),
(103, 'One Piece', 'Eiichiro Oda', 1997, 1, 12, 'cover_1775696797_222.jpg'),
(104, 'Attack on Titan', 'Hajime Isayama', 2009, 1, 12, 'cover_1775696831_739.jpg'),
(105, 'Spy x Family', 'Tatsuya Endo', 2019, 1, 12, 'cover_1775696877_371.jpg'),
(106, 'Demon Slayer', 'Koyoharu Gotouge', 2016, 1, 12, 'cover_1775696912_264.jpg'),
(107, 'Doraemon', 'Fujiko F. Fujio', 1974, 1, 12, 'cover_1775696944_827.jpg'),
(108, 'My Hero Academia', 'Kohei Horikoshi', 2014, 0, 12, 'cover_1775696985_852.jpg'),
(109, 'Si Juki', 'Faza Ibnu Ubaidillah', 2011, 1, 12, 'cover_1775697017_479.jpg'),
(110, 'Naruto', 'Masashi Kishimoto', 1999, 1, 12, 'cover_1775697069_476.jpg'),
(111, 'Dragon Ball', 'Akira Toriyama', 1984, 1, 12, 'cover_1775697127_920.jpg'),
(112, 'Jujutsu Kaisen', 'Gege Akutami', 2018, 1, 12, 'cover_1775697170_651.jpg');

-- --------------------------------------------------------

--
-- Table structure for table `damaged_books`
--

CREATE TABLE `damaged_books` (
  `id` int NOT NULL,
  `buku_id` int DEFAULT NULL,
  `keterangan` text COLLATE utf8mb4_general_ci,
  `tgl_lapor` date DEFAULT NULL,
  `dilaporkan_oleh` int DEFAULT NULL,
  `status` varchar(20) COLLATE utf8mb4_general_ci DEFAULT 'pending',
  `dilaporkan_oleh_user` int DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `damaged_books`
--

INSERT INTO `damaged_books` (`id`, `buku_id`, `keterangan`, `tgl_lapor`, `dilaporkan_oleh`, `status`, `dilaporkan_oleh_user`) VALUES
(2, 11, 'sobek ga bisa', '2026-04-09', 3, 'resolved', NULL),
(3, 19, 'buku nya rusak, robek', '2026-04-09', 3, 'resolved', NULL),
(4, 59, 'halaman nya ada yang hilang', '2026-04-09', 3, 'resolved', NULL),
(5, 26, 'ga bisa di baca', '2026-04-09', 3, 'resolved', NULL),
(6, 14, 'bukunya sobek', '2026-04-11', 5, 'confirmed', NULL),
(7, 20, 'buku robek parah min', '2026-04-12', 3, 'confirmed', NULL),
(8, 22, 'yfcbukudww', '2026-04-12', 3, 'resolved', NULL),
(9, 21, 'hqwft7qbhqbfiqu', '2026-04-12', 3, 'confirmed', NULL),
(10, 11, 'buku agak sobek', '2026-04-17', 3, 'pending', NULL),
(11, 17, 'buku nya sobek sebagian', '2026-04-17', 5, 'pending', NULL),
(12, 8, 'the book cover is torn', '2026-04-17', 7, 'pending', NULL),
(13, 23, 'some parts of the book are missing', '2026-04-17', 4, 'pending', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `denda`
--

CREATE TABLE `denda` (
  `id` int NOT NULL,
  `pinjam_id` int NOT NULL,
  `jumlah_denda` decimal(10,2) NOT NULL,
  `status_bayar` enum('belum','lunas') DEFAULT 'belum',
  `tgl_bayar` datetime DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `denda`
--

INSERT INTO `denda` (`id`, `pinjam_id`, `jumlah_denda`, `status_bayar`, `tgl_bayar`, `created_at`) VALUES
(1, 19, 10000.00, 'lunas', '2026-04-14 21:47:06', '2026-04-14 05:28:59'),
(2, 18, 80000.00, 'belum', NULL, '2026-04-14 05:29:04'),
(3, 17, 10000.00, 'lunas', '2026-04-14 19:11:52', '2026-04-14 05:29:10'),
(4, 14, 80000.00, 'belum', NULL, '2026-04-14 05:29:19'),
(5, 13, 80000.00, 'belum', '2026-04-14 19:11:41', '2026-04-14 05:29:24');

-- --------------------------------------------------------

--
-- Table structure for table `favorit_buku`
--

CREATE TABLE `favorit_buku` (
  `id` int NOT NULL,
  `user_id` int NOT NULL,
  `buku_id` int NOT NULL,
  `urutan` int DEFAULT '1',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `favorit_buku`
--

INSERT INTO `favorit_buku` (`id`, `user_id`, `buku_id`, `urutan`, `created_at`) VALUES
(11, 4, 67, 1, '2026-04-09 12:42:16'),
(12, 4, 22, 2, '2026-04-09 12:42:16'),
(13, 4, 28, 3, '2026-04-09 12:42:16'),
(14, 4, 83, 4, '2026-04-09 12:42:16'),
(15, 4, 52, 5, '2026-04-09 12:42:16'),
(21, 6, 104, 1, '2026-04-11 15:26:34'),
(22, 6, 111, 2, '2026-04-11 15:26:34'),
(23, 6, 26, 3, '2026-04-11 15:26:34'),
(24, 6, 108, 4, '2026-04-11 15:26:34'),
(25, 6, 109, 5, '2026-04-11 15:26:34');

-- --------------------------------------------------------

--
-- Table structure for table `gosend_return`
-- (v20: pengembalian buku via GoSend/GrabExpress dipesan user sendiri + pembayaran denda tanpa tunai)
--

CREATE TABLE `gosend_return` (
  `id` int NOT NULL AUTO_INCREMENT,
  `pinjam_id` int NOT NULL,
  `anggota_id` int NOT NULL,
  `pickup_name` varchar(100) COLLATE utf8mb4_general_ci NOT NULL,
  `pickup_phone` varchar(25) COLLATE utf8mb4_general_ci NOT NULL,
  `pickup_address` text COLLATE utf8mb4_general_ci NOT NULL,
  `pickup_notes` varchar(255) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `pickup_date` date NOT NULL,
  `jarak` varchar(20) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `ongkir_est` int NOT NULL DEFAULT '0',
  `booking_no` varchar(50) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `tracking_url` varchar(255) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `kurir_status` enum('mencari_driver','driver_menuju','buku_diambil','dalam_perjalanan','sampai','dibatalkan') COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'mencari_driver',
  `status` enum('diajukan','dalam_pengiriman','diterima','dibatalkan') COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'diajukan',
  `hari_telat` int NOT NULL DEFAULT '0',
  `denda` int NOT NULL DEFAULT '0',
  `payment_method` varchar(20) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `payment_status` enum('tidak_perlu','belum_dipilih','menunggu_bayar','menunggu_verifikasi','lunas') COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'tidak_perlu',
  `payment_proof` varchar(255) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `paid_at` datetime DEFAULT NULL,
  `admin_note` varchar(255) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `received_at` datetime DEFAULT NULL,
  `courier_service` varchar(20) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `courier_ref` varchar(255) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `ship_proof` varchar(255) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `shipped_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_pinjam` (`pinjam_id`),
  KEY `idx_anggota` (`anggota_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `kategori`
--

CREATE TABLE `kategori` (
  `id` int NOT NULL,
  `nama` varchar(100) COLLATE utf8mb4_general_ci NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `kategori`
--

INSERT INTO `kategori` (`id`, `nama`) VALUES
(1, 'Fiksi'),
(2, 'Sains/Non Fiksi'),
(3, 'Sejarah'),
(4, 'Self Improvment'),
(7, 'Romance'),
(8, 'Thiller'),
(9, 'Horor'),
(10, 'Aksi/Petualangan'),
(11, 'Fantasi'),
(12, 'Komik');

-- --------------------------------------------------------

--
-- Table structure for table `login_history`
--

CREATE TABLE `login_history` (
  `id` int NOT NULL,
  `user_id` int DEFAULT NULL,
  `username` varchar(100) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `role` varchar(20) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `login_time` datetime DEFAULT NULL,
  `ip_address` varchar(50) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `user_agent` text COLLATE utf8mb4_general_ci
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `login_history`
--

INSERT INTO `login_history` (`id`, `user_id`, `username`, `role`, `login_time`, `ip_address`, `user_agent`) VALUES
(1, 2, 'Stephanie', 'admin', '2026-04-08 16:09:19', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(2, 2, 'Stephanie', 'admin', '2026-04-08 16:16:52', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(3, 2, 'Stephanie', 'admin', '2026-04-08 16:34:00', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(4, 4, 'asep_pisan', 'user', '2026-04-08 16:43:07', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(5, 2, 'Stephanie', 'admin', '2026-04-08 16:44:33', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(6, 4, 'asep_pisan', 'user', '2026-04-08 16:47:16', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(7, 2, 'Stephanie', 'admin', '2026-04-08 16:56:40', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(8, 4, 'asep_pisan', 'user', '2026-04-08 16:57:15', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(9, 2, 'Stephanie', 'admin', '2026-04-08 16:57:55', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(10, 4, 'asep_pisan', 'user', '2026-04-08 17:07:06', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(11, 4, 'asep_pisan', 'user', '2026-04-08 18:07:15', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(12, 2, 'Stephanie', 'admin', '2026-04-08 18:09:22', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(13, 4, 'asep_pisan', 'user', '2026-04-08 18:44:39', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(14, 2, 'Stephanie', 'admin', '2026-04-08 19:24:24', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(15, 2, 'Stephanie', 'admin', '2026-04-08 19:34:39', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(16, 4, 'asep_pisan', 'user', '2026-04-08 22:13:06', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(17, 2, 'Stephanie', 'admin', '2026-04-08 22:13:58', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(18, 4, 'asep_pisan', 'user', '2026-04-08 22:38:49', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(19, 2, 'Stephanie', 'admin', '2026-04-08 22:40:32', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(20, 4, 'asep_pisan', 'user', '2026-04-08 23:09:16', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(21, 2, 'Stephanie', 'admin', '2026-04-08 23:10:48', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(22, 4, 'asep_pisan', 'user', '2026-04-08 23:31:32', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(23, 2, 'Stephanie', 'admin', '2026-04-08 23:45:09', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(24, 2, 'Stephanie', 'admin', '2026-04-09 06:45:57', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(25, 4, 'asep_pisan', 'user', '2026-04-09 07:10:22', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(26, 4, 'asep_pisan', 'user', '2026-04-09 07:11:28', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(27, 2, 'Stephanie', 'admin', '2026-04-09 07:12:58', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(28, 4, 'asep_pisan', 'user', '2026-04-09 07:26:26', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(29, 2, 'Stephanie', 'admin', '2026-04-09 07:28:21', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(30, 4, 'asep_pisan', 'user', '2026-04-09 08:14:24', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(31, 4, 'asep_pisan', 'user', '2026-04-09 08:27:16', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(32, 2, 'Stephanie', 'admin', '2026-04-09 08:30:46', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(33, 4, 'asep_pisan', 'user', '2026-04-09 08:39:24', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(34, 2, 'Stephanie', 'admin', '2026-04-09 08:43:11', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(35, 4, 'asep_pisan', 'user', '2026-04-09 08:43:47', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(36, 2, 'Stephanie', 'admin', '2026-04-09 08:58:20', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(37, 2, 'Stephanie', 'admin', '2026-04-09 09:01:00', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(38, 4, 'asep_pisan', 'user', '2026-04-09 09:01:21', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(39, 2, 'Stephanie', 'admin', '2026-04-09 12:10:57', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(40, 4, 'asep_pisan', 'user', '2026-04-09 12:11:51', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(41, 2, 'Stephanie', 'admin', '2026-04-09 12:14:15', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(42, 4, 'asep_pisan', 'user', '2026-04-09 15:01:23', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(43, 2, 'Stephanie', 'admin', '2026-04-09 15:12:42', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(44, 4, 'asep_pisan', 'user', '2026-04-09 15:22:52', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(45, 2, 'Stephanie', 'admin', '2026-04-09 15:26:20', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(46, 4, 'asep_pisan', 'user', '2026-04-09 15:48:19', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(47, 2, 'Stephanie', 'admin', '2026-04-09 16:09:52', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(48, 4, 'asep_pisan', 'user', '2026-04-09 16:10:12', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(49, 2, 'Stephanie', 'admin', '2026-04-09 16:15:28', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(50, 4, 'asep_pisan', 'user', '2026-04-09 16:17:13', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(51, 4, 'asep_pisan', 'user', '2026-04-09 16:19:56', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(52, 2, 'Stephanie', 'admin', '2026-04-09 16:25:24', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(53, 4, 'asep_pisan', 'user', '2026-04-09 16:27:11', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(54, 2, 'Stephanie', 'admin', '2026-04-09 16:31:22', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(55, 4, 'asep_pisan', 'user', '2026-04-09 17:13:21', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(56, 2, 'Stephanie', 'admin', '2026-04-09 17:13:57', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(57, 4, 'asep_pisan', 'user', '2026-04-09 17:14:08', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(58, 2, 'Stephanie', 'admin', '2026-04-09 17:14:29', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(59, 4, 'asep_pisan', 'user', '2026-04-09 17:15:22', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(60, 2, 'Stephanie', 'admin', '2026-04-09 17:22:05', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(61, 4, 'asep_pisan', 'user', '2026-04-09 17:24:05', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(62, 2, 'Stephanie', 'admin', '2026-04-09 17:33:27', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(63, 4, 'asep_pisan', 'user', '2026-04-09 17:33:43', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(64, 4, 'asep_pisan', 'user', '2026-04-09 17:35:21', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(65, 2, 'Stephanie', 'admin', '2026-04-09 17:35:25', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(66, 4, 'asep_pisan', 'user', '2026-04-09 17:36:03', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(67, 4, 'asep_pisan', 'user', '2026-04-09 17:36:56', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(68, 2, 'Stephanie', 'admin', '2026-04-09 17:37:01', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(69, 4, 'asep_pisan', 'user', '2026-04-09 19:06:30', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(70, 2, 'Stephanie', 'admin', '2026-04-09 19:24:12', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(71, 4, 'asep_pisan', 'user', '2026-04-09 19:24:31', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(72, 4, 'asep_pisan', 'user', '2026-04-09 19:34:20', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(73, 2, 'Stephanie', 'admin', '2026-04-09 19:35:19', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(74, 4, 'asep_pisan', 'user', '2026-04-09 19:35:40', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(75, 2, 'Stephanie', 'admin', '2026-04-09 19:36:08', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(76, 4, 'asep_pisan', 'user', '2026-04-09 19:36:26', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(77, 2, 'Stephanie', 'admin', '2026-04-09 19:36:51', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(78, 4, 'asep_pisan', 'user', '2026-04-09 19:37:01', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(79, 2, 'Stephanie', 'admin', '2026-04-09 19:37:13', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(80, 4, 'asep_pisan', 'user', '2026-04-09 19:38:07', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(81, 2, 'Stephanie', 'admin', '2026-04-09 19:39:40', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(82, 2, 'Stephanie', 'admin', '2026-04-09 19:40:20', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(83, 4, 'asep_pisan', 'user', '2026-04-09 19:40:45', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(84, 2, 'Stephanie', 'admin', '2026-04-09 19:42:30', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(85, 4, 'asep_pisan', 'user', '2026-04-09 20:18:18', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(86, 2, 'Stephanie', 'admin', '2026-04-09 21:10:23', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(87, 4, 'asep_pisan', 'user', '2026-04-09 21:12:36', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(88, 4, 'asep_pisan', 'user', '2026-04-10 06:42:41', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(89, 4, 'asep_pisan', 'user', '2026-04-10 06:45:09', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(90, 2, 'Stephanie', 'admin', '2026-04-10 06:45:29', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.2 Safari/605.1.15'),
(91, 5, 'bayu', 'user', '2026-04-10 19:09:37', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(92, 1, 'Kezia', 'admin', '2026-04-10 19:11:19', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(93, 4, 'asep_pisan', 'user', '2026-04-10 19:12:31', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(94, 4, 'Ahmad', 'admin', '2026-04-10 19:13:40', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(95, 4, 'asep_pisan', 'user', '2026-04-10 19:17:28', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(96, 1, 'Kezia', 'admin', '2026-04-10 19:19:49', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(97, 4, 'asep_pisan', 'user', '2026-04-10 19:41:15', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(98, 4, 'asep_pisan', 'user', '2026-04-10 22:00:05', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(99, 1, 'Kezia', 'admin', '2026-04-10 22:00:42', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(100, 4, 'asep_pisan', 'user', '2026-04-10 22:04:21', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(101, 1, 'Kezia', 'admin', '2026-04-10 22:08:44', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(102, 4, 'asep_pisan', 'user', '2026-04-10 22:09:05', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(103, 4, 'asep_pisan', 'user', '2026-04-10 22:22:46', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(104, 1, 'Kezia', 'admin', '2026-04-10 22:45:17', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(105, 4, 'asep_pisan', 'user', '2026-04-10 22:46:05', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(106, 1, 'Kezia', 'admin', '2026-04-10 22:48:20', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(107, 1, 'Kezia', 'admin', '2026-04-10 23:00:26', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(108, 4, 'asep_pisan', 'user', '2026-04-10 23:06:28', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(109, 1, 'Kezia', 'admin', '2026-04-10 23:20:28', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(110, 1, 'Kezia', 'admin', '2026-04-11 08:26:10', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(111, 4, 'asep_pisan', 'user', '2026-04-11 08:30:11', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(112, 4, 'asep_pisan', 'user', '2026-04-11 08:36:18', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(113, 1, 'Kezia', 'admin', '2026-04-11 08:37:16', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(114, 4, 'asep_pisan', 'user', '2026-04-11 08:39:08', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(115, 1, 'Kezia', 'admin', '2026-04-11 09:04:06', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(116, 4, 'asep_pisan', 'user', '2026-04-11 09:04:33', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(117, 4, 'asep_pisan', 'user', '2026-04-11 09:08:47', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(118, 1, 'Kezia', 'admin', '2026-04-11 09:09:11', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(119, 1, 'Kezia', 'admin', '2026-04-11 09:24:48', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(120, 4, 'asep_pisan', 'user', '2026-04-11 12:53:38', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(121, 1, 'Kezia', 'admin', '2026-04-11 13:18:39', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(122, 4, 'asep_pisan', 'user', '2026-04-11 14:47:51', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(123, 1, 'Kezia', 'admin', '2026-04-11 14:48:39', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(124, 1, 'Kezia', 'admin', '2026-04-11 15:06:45', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(125, 4, 'asep_pisan', 'user', '2026-04-11 15:08:15', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(126, 4, 'asep_pisan', 'user', '2026-04-11 15:27:04', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(127, 1, 'Kezia', 'admin', '2026-04-11 20:38:59', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(128, 4, 'asep_pisan', 'user', '2026-04-11 20:39:28', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(129, 1, 'Kezia', 'admin', '2026-04-11 20:39:51', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(130, 4, 'asep_pisan', 'user', '2026-04-11 20:50:43', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(131, 1, 'Kezia', 'admin', '2026-04-11 21:02:12', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(132, 4, 'asep_pisan', 'user', '2026-04-11 21:11:12', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(133, 1, 'Kezia', 'admin', '2026-04-11 21:17:04', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(134, 4, 'asep_pisan', 'user', '2026-04-11 21:38:16', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(135, 1, 'Kezia', 'admin', '2026-04-11 21:46:47', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(136, 6, 'eren_yeager', 'user', '2026-04-11 22:04:04', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(137, 1, 'Kezia', 'admin', '2026-04-11 22:07:28', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(138, 1, 'Kezia', 'admin', '2026-04-11 22:07:32', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(139, 6, 'eren_yeager', 'user', '2026-04-11 22:07:54', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(140, 1, 'Kezia', 'admin', '2026-04-11 22:08:13', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(141, 6, 'eren_yeager', 'user', '2026-04-11 22:08:35', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(142, 1, 'Kezia', 'admin', '2026-04-11 22:09:18', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(143, 6, 'eren_yeager', 'user', '2026-04-11 22:10:54', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(144, 1, 'Kezia', 'admin', '2026-04-11 22:14:30', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(145, 6, 'eren_yeager', 'user', '2026-04-11 22:19:30', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(146, 1, 'Kezia', 'admin', '2026-04-11 22:20:44', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(147, 6, 'eren_yeager', 'user', '2026-04-11 22:21:15', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(148, 1, 'Kezia', 'admin', '2026-04-11 22:26:44', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(149, 1, 'Kezia', 'admin', '2026-04-12 12:09:37', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(150, 6, 'eren_yeager', 'user', '2026-04-12 14:42:01', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(151, 1, 'Kezia', 'admin', '2026-04-12 17:03:45', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(152, 6, 'eren_yeager', 'user', '2026-04-12 20:42:47', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(153, 4, 'asep_pisan', 'user', '2026-04-12 20:45:43', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(154, 1, 'Kezia', 'admin', '2026-04-12 20:49:39', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(155, 4, 'asep_pisan', 'user', '2026-04-12 20:51:37', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(156, 1, 'Kezia', 'admin', '2026-04-12 20:54:46', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(157, 8, 'sinta', 'user', '2026-04-12 21:00:07', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(158, 1, 'Kezia', 'admin', '2026-04-12 21:00:27', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(159, 4, 'asep_pisan', 'user', '2026-04-12 21:45:26', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(160, 1, 'Kezia', 'admin', '2026-04-12 21:46:09', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(161, 4, 'asep_pisan', 'user', '2026-04-12 22:34:15', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(162, 1, 'Kezia', 'admin', '2026-04-12 22:35:06', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(163, 4, 'asep_pisan', 'user', '2026-04-12 22:35:54', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(164, 1, 'Kezia', 'admin', '2026-04-12 22:36:48', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(165, 4, 'asep_pisan', 'user', '2026-04-12 22:37:13', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(166, 1, 'Kezia', 'admin', '2026-04-12 22:37:43', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(167, 4, 'asep_pisan', 'user', '2026-04-12 22:38:48', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(168, 1, 'Kezia', 'admin', '2026-04-12 23:37:27', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(169, 6, 'eren_yeager', 'user', '2026-04-12 23:37:50', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(170, 4, 'asep_pisan', 'user', '2026-04-12 23:38:22', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(171, 1, 'Kezia', 'admin', '2026-04-12 23:38:50', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(172, 4, 'asep_pisan', 'user', '2026-04-12 23:39:30', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(173, 4, 'asep_pisan', 'user', '2026-04-12 23:40:45', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(174, 4, 'Ahmad', 'admin', '2026-04-12 23:42:45', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(175, 4, 'Ahmad', 'admin', '2026-04-13 09:11:16', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(176, 1, 'Kezia', 'admin', '2026-04-13 09:11:42', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(177, 4, 'asep_pisan', 'user', '2026-04-13 09:12:44', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(178, 4, 'Ahmad', 'admin', '2026-04-13 09:26:28', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(179, 1, 'Kezia', 'admin', '2026-04-14 12:27:15', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(180, 4, 'asep_pisan', 'user', '2026-04-14 12:27:35', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(181, 4, 'asep_pisan', 'user', '2026-04-14 12:28:10', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(182, 1, 'Kezia', 'admin', '2026-04-14 12:28:42', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(183, 4, 'asep_pisan', 'user', '2026-04-14 12:29:35', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'),
(184, 4, 'Ahmad', 'admin', '2026-04-14 19:06:03', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36'),
(185, 1, 'Kezia', 'admin', '2026-04-14 21:45:53', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36'),
(186, 4, 'asep_pisan', 'user', '2026-04-14 21:46:36', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36'),
(187, 1, 'Kezia', 'admin', '2026-04-17 19:08:23', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36'),
(188, 4, 'asep_pisan', 'user', '2026-04-17 19:11:01', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36'),
(189, 1, 'Kezia', 'admin', '2026-04-17 19:12:06', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36'),
(190, 6, 'eren_yeager', 'user', '2026-04-17 19:12:18', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36'),
(191, 8, 'sinta', 'user', '2026-04-17 19:13:25', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36'),
(192, 5, 'bayu', 'user', '2026-04-17 19:15:06', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36'),
(193, 1, 'Kezia', 'admin', '2026-04-17 19:16:31', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36'),
(194, 4, 'asep_pisan', 'user', '2026-04-17 19:20:16', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36'),
(195, 1, 'Kezia', 'admin', '2026-04-19 22:19:24', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36'),
(196, 6, 'eren_yeager', 'user', '2026-04-19 22:51:17', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36'),
(197, 1, 'admin', 'admin', '2026-04-20 08:44:52', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36'),
(198, 4, 'asep_pisan', 'user', '2026-04-20 08:45:04', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36'),
(199, 1, 'Kezia', 'admin', '2026-04-21 01:18:51', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36');

-- --------------------------------------------------------

--
-- Table structure for table `mau_dibaca`
--

CREATE TABLE `mau_dibaca` (
  `id` int NOT NULL,
  `anggota_id` int NOT NULL,
  `buku_id` int NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `pinjam`
--

CREATE TABLE `pinjam` (
  `id` int NOT NULL,
  `buku_id` int NOT NULL,
  `anggota_id` int NOT NULL,
  `tgl_pinjam` date NOT NULL,
  `tgl_kembali` date DEFAULT NULL,
  `status` enum('dipinjam','dikembalikan') COLLATE utf8mb4_general_ci DEFAULT 'dipinjam'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `pinjam`
--

INSERT INTO `pinjam` (`id`, `buku_id`, `anggota_id`, `tgl_pinjam`, `tgl_kembali`, `status`) VALUES
(1, 14, 3, '2026-04-09', '2026-04-09', 'dikembalikan'),
(2, 10, 3, '2026-04-09', '2026-04-09', 'dikembalikan'),
(3, 8, 3, '2026-04-09', '2026-04-09', 'dikembalikan'),
(4, 26, 3, '2026-04-09', '2026-04-09', 'dikembalikan'),
(5, 26, 3, '2026-04-09', '2026-04-09', 'dikembalikan'),
(6, 22, 3, '2026-04-09', '2026-04-09', 'dikembalikan'),
(7, 95, 3, '2026-04-09', '2026-04-09', 'dikembalikan'),
(8, 15, 3, '2026-04-09', '2026-04-09', 'dikembalikan'),
(9, 12, 3, '2026-04-09', '2026-04-09', 'dikembalikan'),
(10, 10, 3, '2026-04-09', '2026-04-12', 'dikembalikan'),
(11, 52, 3, '2026-04-09', '2026-04-12', 'dikembalikan'),
(12, 59, 3, '2026-04-09', '2026-04-12', 'dikembalikan'),
(13, 26, 3, '2026-04-10', '2026-04-13', 'dipinjam'),
(14, 108, 5, '2026-04-12', '2026-04-13', 'dipinjam'),
(15, 22, 3, '2026-04-12', '2026-04-14', 'dipinjam'),
(16, 8, 3, '2026-04-12', '2026-04-14', 'dipinjam'),
(17, 28, 3, '2026-04-12', '2026-04-13', 'dipinjam'),
(18, 9, 5, '2026-04-12', '2026-04-13', 'dipinjam'),
(19, 17, 3, '2026-04-12', '2026-04-13', 'dipinjam'),
(20, 89, 3, '2026-04-13', '2026-04-14', 'dipinjam');

-- --------------------------------------------------------

--
-- Table structure for table `pinjam_request`
--

CREATE TABLE `pinjam_request` (
  `id` int NOT NULL,
  `user_id` int NOT NULL,
  `buku_id` int NOT NULL,
  `tgl_request` date NOT NULL,
  `tgl_kembali_rencana` date DEFAULT NULL,
  `catatan` text COLLATE utf8mb4_general_ci,
  `status` enum('menunggu','disetujui','ditolak') COLLATE utf8mb4_general_ci DEFAULT 'menunggu',
  `admin_note` text COLLATE utf8mb4_general_ci,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `pinjam_request`
--

INSERT INTO `pinjam_request` (`id`, `user_id`, `buku_id`, `tgl_request`, `tgl_kembali_rencana`, `catatan`, `status`, `admin_note`, `created_at`) VALUES
(1, 4, 10, '2026-04-09', '2026-04-14', 'mau dibaca', 'disetujui', '', '2026-04-09 09:20:18'),
(2, 4, 52, '2026-04-09', '2026-04-11', 'mau dibaca', 'disetujui', 'dijaga buku dengan baik', '2026-04-09 10:35:18'),
(3, 4, 59, '2026-04-09', '2026-04-16', NULL, 'disetujui', '', '2026-04-09 12:39:25'),
(4, 4, 26, '2026-04-10', '2026-04-13', 'cgcgjyjy', 'disetujui', 'ya ambuil', '2026-04-10 12:19:29'),
(5, 6, 108, '2026-04-11', '2026-04-13', NULL, 'disetujui', '45452', '2026-04-11 15:14:10'),
(6, 4, 22, '2026-04-12', '2026-04-14', NULL, 'disetujui', '', '2026-04-12 15:34:52'),
(7, 4, 8, '2026-04-12', '2026-04-14', 'guhvkb', 'disetujui', '', '2026-04-12 15:36:23'),
(8, 6, 9, '2026-04-12', '2026-04-13', NULL, 'disetujui', '', '2026-04-12 16:38:14'),
(9, 4, 28, '2026-04-12', '2026-04-13', NULL, 'disetujui', '', '2026-04-12 16:38:43'),
(10, 4, 17, '2026-04-12', '2026-04-13', NULL, 'disetujui', '', '2026-04-12 16:41:02'),
(11, 4, 89, '2026-04-13', '2026-04-14', NULL, 'disetujui', '', '2026-04-13 02:26:08'),
(12, 4, 12, '2026-04-17', '2026-04-18', NULL, 'menunggu', NULL, '2026-04-17 12:11:28'),
(13, 6, 12, '2026-04-17', '2026-04-19', NULL, 'menunggu', NULL, '2026-04-17 12:12:48'),
(14, 8, 16, '2026-04-17', '2026-04-20', NULL, 'menunggu', NULL, '2026-04-17 12:13:48'),
(15, 5, 25, '2026-04-17', '2026-04-21', NULL, 'menunggu', NULL, '2026-04-17 12:15:27');

-- --------------------------------------------------------

--
-- Table structure for table `reviews`
--

CREATE TABLE `reviews` (
  `id` int NOT NULL,
  `user_id` int DEFAULT NULL,
  `buku_id` int DEFAULT NULL,
  `rating` int DEFAULT NULL,
  `komentar` text COLLATE utf8mb4_general_ci,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `sudah_dibaca`
--

CREATE TABLE `sudah_dibaca` (
  `id` int NOT NULL,
  `anggota_id` int NOT NULL,
  `buku_id` int NOT NULL,
  `tgl_selesai` date DEFAULT NULL,
  `rating` tinyint DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `user_notifications` (v32: notifikasi pribadi dari admin ke member, mis. alasan foto profil/banner dihapus)
--

CREATE TABLE `user_notifications` (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `admin_id` int DEFAULT NULL,
  `type` varchar(30) COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'info',
  `title` varchar(200) COLLATE utf8mb4_general_ci NOT NULL,
  `message` text COLLATE utf8mb4_general_ci,
  `reason` text COLLATE utf8mb4_general_ci,
  `is_read` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_read` (`user_id`,`is_read`),
  KEY `idx_user_created` (`user_id`,`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int NOT NULL,
  `nama` varchar(100) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `firstname` varchar(50) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `lastname` varchar(50) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `email` varchar(100) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `no_hp` varchar(20) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `phone` varchar(20) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `username` varchar(50) COLLATE utf8mb4_general_ci NOT NULL,
  `password` varchar(255) COLLATE utf8mb4_general_ci NOT NULL,
  `role` enum('admin','user') COLLATE utf8mb4_general_ci DEFAULT 'user',
  `bio` text COLLATE utf8mb4_general_ci,
  `avatar` varchar(255) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `banner` varchar(255) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `banner_preset` varchar(20) COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'library',
  `banner_pos` tinyint unsigned NOT NULL DEFAULT '50',
  `avatar_frame` varchar(20) COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'classic',
  `status_emoji` varchar(16) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `status_text` varchar(80) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `fav_quote` varchar(220) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `quote_by` varchar(60) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `reading_goal` smallint unsigned NOT NULL DEFAULT '12',
  `pinned_badges` varchar(80) COLLATE utf8mb4_general_ci DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `nama`, `firstname`, `lastname`, `email`, `no_hp`, `phone`, `username`, `password`, `role`, `bio`) VALUES
(1, 'Admin Perpus', 'Admin', 'Perpus', 'admin@perpus.com', '08123456789', '08123456789', 'admin', 'admin123', 'admin', NULL),
(2, 'Andi Saputra', 'Andi', 'Saputra', 'andi@gmail.com', '081234567890', '081234567890', 'andi', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'user', NULL),
(3, 'Siti Rahayu', 'Siti', 'Rahayu', 'siti@gmail.com', '089876543210', '089876543210', 'siti', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'user', NULL),
(4, 'Asep pisan', 'Asep', 'pisan', NULL, '082294817127', '082294817127', 'asep_pisan', '$2y$10$yMFF1au3BOW/A/XvKcxFAOjJnoQgxvaLRZWGTHhgWTdgWU2kbWfn.', 'user', NULL),
(5, 'bayu anggara', 'bayu', 'anggara', NULL, '0811664384', '0811664384', 'bayu', '$2y$10$C4cR/zy7wPfvI0GcNyVOfuKgTvA5KI4KqrBJEOaaJPT.eXR3C6/Ne', 'user', NULL),
(6, 'eren yeager', 'eren', 'yeager', NULL, '08214347', '08214347', 'eren_yeager', '$2y$10$oYjM/TyffvVhaRmMoPgTNOH8Bf.mDCsMyqrcN/ypuu0x3TGIwroZS', 'user', NULL),
(7, 'santi ohm', 'santi', 'ohm', NULL, '08214347', '08214347', 'santi', '$2y$10$1UqBsUlrtB/UWYuCxTPjEOxVnGOAcGqBU71yIGK0gM.sf.Q5uSdiy', 'user', NULL),
(8, 'sinta ohm', 'sinta', 'ohm', NULL, '08214347', '08214347', 'sinta', '$2y$10$TMUyQFPUNNTzJPY9HgEeEO/zVC2C1X9CSmYqyJeJ0cukAidV1YCUG', 'user', NULL);


-- --------------------------------------------------------

--
-- Table structure for table `wishlist`
--

CREATE TABLE `wishlist` (
  `id` int NOT NULL,
  `user_id` int DEFAULT NULL,
  `buku_id` int DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Indexes for dumped tables
--

--
-- Indexes for table `anggota`
--
ALTER TABLE `anggota`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `username` (`username`),
  ADD UNIQUE KEY `email` (`email`);

--
-- Indexes for table `announcements`
--
ALTER TABLE `announcements`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `announcement_reads`
--
ALTER TABLE `announcement_reads`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_read` (`anggota_id`,`announcement_id`);

--
-- Indexes for table `ann_read_log`
--
ALTER TABLE `ann_read_log`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uniq_user_ann` (`user_id`,`announcement_id`);

--
-- Indexes for table `buku`
--
ALTER TABLE `buku`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fk_buku_kategori` (`kategori_id`);

--
-- Indexes for table `damaged_books`
--
ALTER TABLE `damaged_books`
  ADD PRIMARY KEY (`id`),
  ADD KEY `buku_id` (`buku_id`);

--
-- Indexes for table `denda`
--
ALTER TABLE `denda`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `favorit_buku`
--
ALTER TABLE `favorit_buku`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `user_buku` (`user_id`,`buku_id`),
  ADD KEY `buku_id` (`buku_id`);

--
-- Indexes for table `kategori`
--
ALTER TABLE `kategori`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `login_history`
--
ALTER TABLE `login_history`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `mau_dibaca`
--
ALTER TABLE `mau_dibaca`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uniq_anggota_buku` (`anggota_id`,`buku_id`);

--
-- Indexes for table `pinjam`
--
ALTER TABLE `pinjam`
  ADD PRIMARY KEY (`id`),
  ADD KEY `buku_id` (`buku_id`),
  ADD KEY `anggota_id` (`anggota_id`);

--
-- Indexes for table `pinjam_request`
--
ALTER TABLE `pinjam_request`
  ADD PRIMARY KEY (`id`),
  ADD KEY `buku_id` (`buku_id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `reviews`
--
ALTER TABLE `reviews`
  ADD PRIMARY KEY (`id`),
  ADD KEY `buku_id` (`buku_id`);

--
-- Indexes for table `sudah_dibaca`
--
ALTER TABLE `sudah_dibaca`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uniq_anggota_buku` (`anggota_id`,`buku_id`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `username` (`username`),
  ADD UNIQUE KEY `email` (`email`);

--
-- Indexes for table `wishlist`
--
ALTER TABLE `wishlist`
  ADD PRIMARY KEY (`id`),
  ADD KEY `buku_id` (`buku_id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `anggota`
--
ALTER TABLE `anggota`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `announcements`
--
ALTER TABLE `announcements`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `announcement_reads`
--
ALTER TABLE `announcement_reads`
  MODIFY `id` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `ann_read_log`
--
ALTER TABLE `ann_read_log`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `buku`
--
ALTER TABLE `buku`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=113;

--
-- AUTO_INCREMENT for table `damaged_books`
--
ALTER TABLE `damaged_books`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=14;

--
-- AUTO_INCREMENT for table `denda`
--
ALTER TABLE `denda`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `favorit_buku`
--
ALTER TABLE `favorit_buku`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=26;

--
-- AUTO_INCREMENT for table `kategori`
--
ALTER TABLE `kategori`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=13;

--
-- AUTO_INCREMENT for table `login_history`
--
ALTER TABLE `login_history`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=200;

--
-- AUTO_INCREMENT for table `mau_dibaca`
--
ALTER TABLE `mau_dibaca`
  MODIFY `id` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `pinjam`
--
ALTER TABLE `pinjam`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=21;

--
-- AUTO_INCREMENT for table `pinjam_request`
--
ALTER TABLE `pinjam_request`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=16;

--
-- AUTO_INCREMENT for table `reviews`
--
ALTER TABLE `reviews`
  MODIFY `id` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `sudah_dibaca`
--
ALTER TABLE `sudah_dibaca`
  MODIFY `id` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT for table `wishlist`
--
ALTER TABLE `wishlist`
  MODIFY `id` int NOT NULL AUTO_INCREMENT;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `announcement_reads`
--
ALTER TABLE `announcement_reads`
  ADD CONSTRAINT `announcement_reads_ibfk_1` FOREIGN KEY (`anggota_id`) REFERENCES `anggota` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `buku`
--
ALTER TABLE `buku`
  ADD CONSTRAINT `fk_buku_kategori` FOREIGN KEY (`kategori_id`) REFERENCES `kategori` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `damaged_books`
--
ALTER TABLE `damaged_books`
  ADD CONSTRAINT `damaged_books_ibfk_1` FOREIGN KEY (`buku_id`) REFERENCES `buku` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `favorit_buku`
--
ALTER TABLE `favorit_buku`
  ADD CONSTRAINT `favorit_buku_ibfk_1` FOREIGN KEY (`buku_id`) REFERENCES `buku` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `pinjam`
--
ALTER TABLE `pinjam`
  ADD CONSTRAINT `pinjam_ibfk_1` FOREIGN KEY (`buku_id`) REFERENCES `buku` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `pinjam_ibfk_2` FOREIGN KEY (`anggota_id`) REFERENCES `anggota` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `pinjam_request`
--
ALTER TABLE `pinjam_request`
  ADD CONSTRAINT `pinjam_request_ibfk_1` FOREIGN KEY (`buku_id`) REFERENCES `buku` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `pinjam_request_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `reviews`
--
ALTER TABLE `reviews`
  ADD CONSTRAINT `reviews_ibfk_1` FOREIGN KEY (`buku_id`) REFERENCES `buku` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `wishlist`
--
ALTER TABLE `wishlist`
  ADD CONSTRAINT `wishlist_ibfk_1` FOREIGN KEY (`buku_id`) REFERENCES `buku` (`id`) ON DELETE CASCADE;
--
-- v20: penanda "sudah dibaca" otomatis untuk semua buku yang sudah pernah dikembalikan
--
INSERT IGNORE INTO `sudah_dibaca` (`anggota_id`, `buku_id`, `tgl_selesai`)
SELECT p.`anggota_id`, p.`buku_id`, MAX(p.`tgl_kembali`)
FROM `pinjam` p
WHERE p.`status` = 'dikembalikan'
GROUP BY p.`anggota_id`, p.`buku_id`;

--
-- v21: posisi perabot "Ruang Tamu" di dashboard user (disimpan per user)
--
CREATE TABLE IF NOT EXISTS `room_layout` (
  `user_id` int NOT NULL,
  `layout` text NOT NULL,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- v22: hewan peliharaan di "Ruang Tamu" dashboard user (maks. 3 per user, diatur di includes/pets.php)
--
CREATE TABLE IF NOT EXISTS `pets` (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `nama` varchar(30) COLLATE utf8mb4_general_ci NOT NULL,
  `jenis` enum('kucing','anjing','kelinci','hamster','burung') COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'kucing',
  `warna` tinyint unsigned NOT NULL DEFAULT '0',
  `kenyang` tinyint unsigned NOT NULL DEFAULT '80',
  `senang` tinyint unsigned NOT NULL DEFAULT '80',
  `xp` int unsigned NOT NULL DEFAULT '0',
  `stat_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `last_fed` timestamp NULL DEFAULT NULL,
  `last_played` timestamp NULL DEFAULT NULL,
  `last_pet` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_pets_user` (`user_id`),
  CONSTRAINT `fk_pets_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- v24/v25: contoh sinopsis (sisanya diisi admin lewat Books → 📖 atau Edit/Add Book)
--
UPDATE `buku` SET `sinopsis`='Raib, siswi SMA yang menyimpan rahasia besar: ia bisa menghilang. Bersama dua sahabatnya, Seli dan Ali, ia terseret ke dunia paralel yang tak terlihat dari Bumi — dunia dengan klan, makhluk, dan bahaya tersendiri. Dari sinilah petualangan mereka dimulai.' WHERE `id`=8 AND (`sinopsis` IS NULL OR `sinopsis`='');
UPDATE `buku` SET `sinopsis`='Harry, anak yatim yang tinggal bersama keluarga Dursley, mendapati di ulang tahunnya yang ke-11 bahwa ia seorang penyihir dan diundang ke Sekolah Sihir Hogwarts. Di sana ia menemukan sahabat, rahasia, dan petunjuk tentang Batu Bertuah yang diincar penyihir jahat.' WHERE `id`=10 AND (`sinopsis` IS NULL OR `sinopsis`='');
UPDATE `buku` SET `sinopsis`='Ceony Twill terpaksa magang pada Magician Thane untuk mempelajari sihir kertas, padahal ia mengincar logam. Ketika seorang penyihir jahat merebut jantung gurunya, Ceony harus masuk ke dalam dunia yang berbahaya untuk menyelamatkannya.' WHERE `id`=15 AND (`sinopsis` IS NULL OR `sinopsis`='');
UPDATE `buku` SET `sinopsis`='Sung Jinwoo adalah pemburu monster peringkat terendah yang nyaris tak berdaya. Setelah selamat dari dungeon mematikan, ia mendapat kemampuan unik untuk terus naik level dan perlahan menjadi pemburu yang paling kuat.' WHERE `id`=17 AND (`sinopsis` IS NULL OR `sinopsis`='');
UPDATE `buku` SET `sinopsis`='Sindiran tajam tentang sekelompok hewan peternakan yang mengusir pemilik manusianya demi hidup setara. Tetapi seiring waktu, para babi merebut kekuasaan dan prinsip persamaan itu diputarbalikkan.' WHERE `id`=22 AND (`sinopsis` IS NULL OR `sinopsis`='');
UPDATE `buku` SET `sinopsis`='Memoar Tara Westover, yang tumbuh di keluarga survivalis di pegunungan Idaho tanpa sekolah formal. Ia baru masuk kelas pada usia 17 tahun, lalu menempuh pendidikan hingga universitas ternama sambil bergulat dengan kesetiaan pada keluarganya.' WHERE `id`=23 AND (`sinopsis` IS NULL OR `sinopsis`='');
UPDATE `buku` SET `sinopsis`='Charles Duhigg menjelaskan bagaimana kebiasaan terbentuk lewat siklus isyarat, rutinitas, dan hadiah, serta bagaimana kebiasaan dapat diubah — pada individu, organisasi, maupun masyarakat.' WHERE `id`=25 AND (`sinopsis` IS NULL OR `sinopsis`='');
UPDATE `buku` SET `sinopsis`='Novel tentang Biru Laut, mahasiswa aktivis yang diculik pada akhir masa Orde Baru. Kisahnya dituturkan dari dua sisi: dirinya yang bertahan dalam penyekapan, dan keluarga yang terus mencarinya.' WHERE `id`=31 AND (`sinopsis` IS NULL OR `sinopsis`='');
UPDATE `buku` SET `sinopsis`='Minke, pelajar pribumi di masa kolonial Belanda, jatuh cinta pada Annelies, putri Nyai Ontosoroh. Hubungan mereka mempertemukannya dengan ketidakadilan hukum kolonial dan membuka matanya tentang bangsanya sendiri.' WHERE `id`=37 AND (`sinopsis` IS NULL OR `sinopsis`='');
UPDATE `buku` SET `sinopsis`='Mark Manson mengajak pembaca berhenti mengejar hidup yang selalu positif dan mulai memilih dengan sadar hal-hal yang memang layak dipedulikan.' WHERE `id`=40 AND (`sinopsis` IS NULL OR `sinopsis`='');
UPDATE `buku` SET `sinopsis`='Pengantar filsafat Stoa untuk kehidupan sehari-hari: membedakan hal yang bisa dan tidak bisa dikendalikan, serta mengelola emosi negatif agar hidup lebih tenang.' WHERE `id`=41 AND (`sinopsis` IS NULL OR `sinopsis`='');
UPDATE `buku` SET `sinopsis`='Morgan Housel menunjukkan bahwa keputusan finansial lebih ditentukan oleh perilaku dan psikologi daripada pengetahuan teknis, lewat serangkaian kisah pendek tentang uang.' WHERE `id`=42 AND (`sinopsis` IS NULL OR `sinopsis`='');
UPDATE `buku` SET `sinopsis`='James Clear memaparkan cara membangun kebiasaan baik dan meninggalkan kebiasaan buruk lewat perubahan kecil yang konsisten, dengan empat hukum perubahan perilaku yang mudah dipraktikkan.' WHERE `id`=48 AND (`sinopsis` IS NULL OR `sinopsis`='');
UPDATE `buku` SET `sinopsis`='Di masa depan yang dilanda bencana besar, Lail kehilangan keluarganya saat masih remaja. Pertemuannya dengan Esok membawanya belajar tentang kehilangan, ingatan, dan melupakan.' WHERE `id`=51 AND (`sinopsis` IS NULL OR `sinopsis`='');
UPDATE `buku` SET `sinopsis`='Milea, siswi pindahan dari Jakarta ke Bandung pada tahun 1990, bertemu Dilan — siswa SMA yang unik, jenaka, dan berani. Kisah cinta mereka dituturkan dengan gaya yang hangat dan khas.' WHERE `id`=56 AND (`sinopsis` IS NULL OR `sinopsis`='');
UPDATE `buku` SET `sinopsis`='Ishigami, guru matematika yang jenius, membantu tetangganya menutupi sebuah pembunuhan dengan rencana yang nyaris sempurna. Fisikawan Yukawa, kawan lamanya, ikut turun tangan menyelidiki.' WHERE `id`=62 AND (`sinopsis` IS NULL OR `sinopsis`='');

COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
