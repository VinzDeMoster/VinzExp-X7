#!/bin/bash
# =====================================================
#  VinzTool Launcher
#  Banner besar -> Login -> Menu pilih tool
#  Catatan: login ini HANYA pembatas lokal sederhana,
#  BUKAN sistem keamanan sungguhan (lihat catatan di chat).
# =====================================================

USERNAME_VALID="vinzofc"
PASSWORD_VALID="vinzx7"

clear_screen() { clear; }

show_banner() {
    clear_screen
    if command -v figlet >/dev/null 2>&1; then
        figlet -w 100 "VinzTool" 2>/dev/null | (command -v lolcat >/dev/null 2>&1 && lolcat || cat)
    else
        echo "=============================="
        echo "         V I N Z T O O L"
        echo "=============================="
    fi
    echo "          Kali Linux Pentest Toolkit"
    echo ""
}

login_gate() {
    show_banner
    local tries=0
    while true; do
        read -rp "Username : " uname
        read -rsp "Password : " pass
        echo ""
        if [[ "$uname" == "$USERNAME_VALID" && "$pass" == "$PASSWORD_VALID" ]]; then
            echo "[OK] Login berhasil."
            sleep 1
            return 0
        else
            tries=$((tries+1))
            echo "[GAGAL] Username/password salah. (percobaan: $tries)"
            sleep 1
            show_banner
            if [[ $tries -ge 5 ]]; then
                echo "Terlalu banyak percobaan gagal. Keluar."
                exit 1
            fi
        fi
    done
}

run_banner_tool() {
    # Banner besar sebelum menjalankan tool apapun
    clear_screen
    if command -v figlet >/dev/null 2>&1; then
        figlet -w 100 "$1" 2>/dev/null | (command -v lolcat >/dev/null 2>&1 && lolcat || cat)
    else
        echo "### MENJALANKAN: $1 ###"
    fi
    echo ""
    sleep 1
}

pause() {
    echo ""
    read -rp "Tekan ENTER untuk kembali ke menu..." _
}

check_cmd() {
    command -v "$1" >/dev/null 2>&1
}

# Deteksi apakah ini jalan di atas Termux (HP) atau Linux biasa (PC/laptop).
# - Termux: proot-distro menaruh /etc/proot-distro-name / variabel khas Termux
#   ikut terwarisi, dan hardware Wi-Fi HP tidak expose monitor mode.
# - Linux desktop asli: tidak ada jejak Termux sama sekali.
is_phone_env() {
    if [[ -n "$TERMUX_VERSION" ]]; then
        return 0
    fi
    if [[ -d /data/data/com.termux ]]; then
        return 0
    fi
    if grep -qi "android" /proc/version 2>/dev/null; then
        return 0
    fi
    return 1
}

# Daftar tool yang butuh akses hardware/driver khusus yang biasanya
# tidak tersedia/diizinkan di HP (monitor mode Wi-Fi, dsb).
is_phone_limited_tool() {
    case "$1" in
        aircrack-ng|bettercap) return 0 ;;
        *) return 1 ;;
    esac
}

menu() {
    while true; do
        clear_screen
        echo "============= VINZTOOL MENU ============="
        echo " 1) Nuclei"
        echo " 2) Nmap"
        echo " 3) Masscan"
        echo " 4) John the Ripper"
        echo " 5) Hydra"
        echo " 6) Hashcat"
        echo " 7) FFUF"
        echo " 8) Nikto"
        echo " 9) WhatWeb"
        echo "10) WPScan"
        echo "11) SQLMap"
        echo "12) Aircrack-ng"
        echo "13) Bettercap"
        echo "14) Tshark"
        echo "15) SET (Social Engineering Toolkit)"
        echo "16) NetExec"
        echo " 0) Keluar"
        echo "==========================================="
        read -rp "Pilih nomor tool: " pilih

        case "$pilih" in
            1) tool=nuclei; label="Nuclei" ;;
            2) tool=nmap; label="Nmap" ;;
            3) tool=masscan; label="Masscan" ;;
            4) tool=john; label="John The Ripper" ;;
            5) tool=hydra; label="Hydra" ;;
            6) tool=hashcat; label="Hashcat" ;;
            7) tool=ffuf; label="FFUF" ;;
            8) tool=nikto; label="Nikto" ;;
            9) tool=whatweb; label="WhatWeb" ;;
            10) tool=wpscan; label="WPScan" ;;
            11) tool=sqlmap; label="SQLMap" ;;
            12) tool=aircrack-ng; label="Aircrack-ng" ;;
            13) tool=bettercap; label="Bettercap" ;;
            14) tool=tshark; label="Tshark" ;;
            15) tool=setoolkit; label="SET" ;;
            16) tool=netexec; label="NetExec" ;;
            0) echo "Keluar..."; exit 0 ;;
            *) echo "Pilihan tidak valid."; sleep 1; continue ;;
        esac

        if ! check_cmd "$tool"; then
            run_banner_tool "$label"
            echo "[!] '$tool' belum terinstall atau tidak ditemukan di PATH."
            echo "    Jalankan ulang install.sh atau install manual: apt install $tool"
            pause
            continue
        fi

        if is_phone_limited_tool "$tool" && is_phone_env; then
            run_banner_tool "$label"
            echo "[!] '$label' butuh akses hardware/driver (mis. monitor mode Wi-Fi)"
            echo "    yang tidak didukung saat dijalankan dari HP/Termux."
            echo "    Jalankan ulang toolkit ini di Linux (PC/laptop) agar $label bisa dipakai."
            pause
            continue
        fi

        run_banner_tool "$label"
        echo "Masukkan argumen untuk $label (kosongkan lalu ENTER untuk lihat --help):"
        read -rp "> " args
        if [[ -z "$args" ]]; then
            "$tool" --help 2>&1 | head -n 40
        else
            # shellcheck disable=SC2086
            "$tool" $args
        fi
        pause
    done
}

login_gate
menu
