# KUROZI VPS Terminal

Installer tema Bash global untuk VPS Ubuntu dan Debian.

## Fitur
- Dashboard otomatis saat membuka sesi Bash interaktif.
- Logo KUROZI dengan warna cyan, hijau, dan ungu.
- Informasi hostname, OS, kernel, jumlah CPU, load, IP, dan uptime.
- Bar penggunaan RAM dan informasi disk.
- Prompt terminal dua baris.
- Alias praktis: `sysinfo`, `ram`, `disk`, `ports`, `myip`, dan `processes`.
- Tidak mengubah konfigurasi SSH atau layanan VPS.
- Tidak menjalankan perintah update atau upgrade otomatis.

## Instalasi otomatis

Jalankan di VPS Ubuntu/Debian:

```bash
curl -fsSL https://raw.githubusercontent.com/kuroziitamvan/BashVps/main/install.sh | sudo bash
```

Jika sudah login sebagai root:

```bash
curl -fsSL https://raw.githubusercontent.com/kuroziitamvan/BashVps/main/install.sh | bash
```

Keluar dari SSH, lalu login kembali untuk melihat dashboard.

## File yang dipasang

- `/etc/bash_custom` menyimpan tema dan alias.
- `/etc/profile.d/00-kurozi.sh` mengaktifkan tema untuk login Bash.
- `/etc/bash.bashrc` mengaktifkan tema untuk shell Bash interaktif non-login.

## Uninstall

Jalankan sebagai root:

```bash
rm -f /etc/bash_custom /etc/profile.d/00-kurozi.sh
sed -i '/# KUROZI GLOBAL BASH THEME/,+3d' /etc/bash.bashrc
```

Tema hanya berlaku untuk Bash interaktif. Shell lain seperti Zsh tidak diubah.
