# KUROZI VPS Terminal V4

Dashboard Bash global untuk VPS Ubuntu dan Debian.

## Tampilan dan fitur

- Dashboard otomatis saat membuka Bash interaktif.
- Logo KUROZI dengan tema cyan, biru, ungu, dan hijau.
- Panel informasi host, OS, kernel, CPU, arsitektur, virtualisasi, IP, uptime, dan load average.
- Monitor RAM dengan progress bar, disk, dan swap.
- Prompt dua baris dengan warna.
- Shortcut untuk system info, RAM, disk, port, IP, dan proses.
- Perintah `kurozi` untuk refresh dashboard.
- Perintah `kurozi-help` untuk melihat shortcut.

Installer tidak mengganti Bash, mengubah SSH, memasang paket tambahan, atau menjalankan upgrade sistem.

## Install

Jalankan di Ubuntu/Debian:

```bash
curl -fsSL https://raw.githubusercontent.com/kuroziitamvan/BashVps/main/install.sh | sudo bash
```

Jika sudah login sebagai root:

```bash
curl -fsSL https://raw.githubusercontent.com/kuroziitamvan/BashVps/main/install.sh | bash
```

Keluar dari SSH lalu login kembali.

## Shortcut

| Perintah | Fungsi |
|---|---|
| `kurozi` | Refresh dashboard |
| `kurozi-help` | Daftar shortcut |
| `sysinfo` | Info sistem |
| `ram` | Penggunaan RAM |
| `disk` | Penggunaan disk |
| `ports` | Port yang listen |
| `myip` | IP server |
| `processes` | Proses dengan penggunaan CPU tertinggi |

## File yang dipasang

- `/etc/bash_custom`
- `/etc/profile.d/00-kurozi.sh`
- Satu blok pemanggil di `/etc/bash.bashrc`

Tema hanya berjalan pada Bash interaktif. Shell lain tidak diubah.

## Uninstall

Jalankan sebagai root:

```bash
rm -f /etc/bash_custom /etc/profile.d/00-kurozi.sh
sed -i '/# KUROZI GLOBAL BASH THEME/,+3d' /etc/bash.bashrc
```
