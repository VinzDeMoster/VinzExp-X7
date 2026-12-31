# VinzTool

Menu toolkit pentest untuk Kali Linux. Gunakan hanya pada sistem milik sendiri atau yang sudah memberi izin tertulis.

## 1. Siapkan Kali Linux dulu

### HP (Termux dari F-Droid)

    pkg update && pkg install -y proot-distro git
    proot-distro install kalilinux/kali-rolling --name kali-rolling
    proot-distro login kali-rolling

Jika proot-distro versi lama (4.x), update dulu: `pkg upgrade`.

Jika file proyek ada di folder Download HP: jalankan `termux-setup-storage`, lalu masuk dengan
`proot-distro login kali-rolling --bind /sdcard:/sdcard`.

### Windows (WSL), di PowerShell Administrator

    wsl --install -d kali-linux

### PC / Laptop / VM

Unduh installer atau image VM dari https://www.kali.org/get-kali/

## 2. Jalankan (di dalam Kali)

    cd vinzexp-x7
    bash install.sh

Menu langsung terbuka setelah instalasi. Berikutnya cukup ketik `vinztool`.
Sebagian fitur (mis. scan SYN nmap, masscan) butuh root: `sudo vinztool` di PC.

## Catatan

- Aircrack-ng dan Bettercap dinonaktifkan di HP. Di WSL/VM, fitur Wi-Fi butuh adapter yang mendukung.
- Login hanya pembatas sederhana (password tertulis di `launcher.sh`), bukan pengaman.
