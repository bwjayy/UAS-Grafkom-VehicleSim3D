# UAS-Grafkom-VehicleSim3D

Simulasi kendaraan 3D bergaya Hill Climb menggunakan Processing (Java Mode, renderer P3D). Proyek ini dibuat untuk memenuhi tugas UAS mata kuliah Grafika Komputer.

## Cara Menjalankan

1. Buka folder `HillClimb3D` di Processing IDE atau VS Code dengan ekstensi Processing.
2. Pastikan seluruh file `.pde` berada dalam satu folder bernama `HillClimb3D`.
3. Buka `HillClimb3D.pde` lalu jalankan.

Kanvas berjalan pada ukuran `1000 x 600` piksel dengan renderer `P3D`.

## Kontrol Keyboard

| Tombol | Fungsi |
| :--- | :--- |
| `D` atau Panah Kanan | Gas (maju, mengurangi bensin) |
| `A` atau Panah Kiri | Rem atau mundur (mengurangi bensin) |
| `L` | Menyalakan atau mematikan lampu depan |
| `C` | Mengganti mode kamera (Belakang, Samping, Atas) |
| `R` | Mengatur ulang posisi mobil, jarak, bensin (100%), dan kamera |

Jika bensin habis (`0%`), pedal gas dan rem tidak berfungsi dan mobil melambat hingga berhenti. Tekan `R` untuk memulai ulang.

## Struktur Proyek dan Pembagian Tugas

| File | Modul | Anggota |
| :--- | :--- | :--- |
| `HillClimb3D.pde` | Main loop dan variabel kontrak global | Muhammad Farhan |
| `Vehicle.pde` | Model mobil 3D  dan 4 roda | Muhammad Farhan |
| `Terrain.pde` | Kurva lintasan bukit dan tekstur UV | Arya |
| `LightingEnv.pde` | Pencahayaan, material, 3 mode kamera, siklus langit, dan lingkungan | Farhan Hariri |
| `ControlsHUD.pde` | Input keyboard, pembaruan state simulasi, dan HUD 2D | Bagus |

## Catatan Batasan

Simulasi ini menggunakan pendekatan visual, bukan simulasi fisika penuh. Mobil tidak memiliki deteksi tabrakan dengan objek pinggir jalan, tidak tergelincir mundur akibat gravitasi saat berhenti di tanjakan, dan tekstur lintasan secara default dibuat secara prosedural tanpa file gambar eksternal.