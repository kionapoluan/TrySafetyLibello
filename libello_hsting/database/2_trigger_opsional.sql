-- OPSIONAL: jalankan SETELAH 1_libello_database.sql, hanya jika hosting mengizinkan trigger.
-- Kalau error 'TRIGGER privilege' / 'SUPER', abaikan: register.php otomatis mengisi tabel anggota sendiri.

--
-- Triggers `users`
--
DELIMITER $$
CREATE TRIGGER `sync_users_to_anggota` AFTER INSERT ON `users` FOR EACH ROW BEGIN
    IF NEW.role = 'user' THEN
        INSERT IGNORE INTO anggota (nama, email, no_hp, username, password)
        VALUES (NEW.nama, NEW.email, NEW.no_hp, NEW.username, NEW.password);
    END IF;
END
$$
DELIMITER ;
