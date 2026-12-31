#!/bin/bash
# VinzTool Installer
# Dijalankan DI DALAM Kali Linux (PC, VM, WSL, atau proot-distro di Termux).
# Cara install Kali: lihat README.md

if ! grep -q '^ID=kali' /etc/os-release 2>/dev/null; then
    echo "[!] Ini bukan Kali Linux."
    echo "    Install/masuk ke Kali dulu (lihat README.md), lalu jalankan: bash install.sh"
    exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

SUDO=""
if [[ $EUID -ne 0 ]]; then
    SUDO="sudo"
fi

echo "[*] Update daftar paket..."
$SUDO apt update || { echo "[FATAL] apt update gagal. Cek internet/repo."; exit 1; }

# Dipasang satu per satu supaya satu paket gagal tidak membatalkan yang lain
FAILED=()
for pkg in figlet lolcat nmap masscan john hydra hashcat ffuf nikto whatweb \
           wpscan sqlmap aircrack-ng bettercap tshark set nuclei netexec; do
    echo "=== Install $pkg ==="
    $SUDO apt install -y "$pkg" || FAILED+=("$pkg")
done

printf '#!/bin/bash\nexec bash "%s/launcher.sh" "$@"\n' "$SCRIPT_DIR" \
    | $SUDO tee /usr/local/bin/vinztool >/dev/null
$SUDO chmod +x /usr/local/bin/vinztool

if [[ ${#FAILED[@]} -gt 0 ]]; then
    echo "[!] Gagal diinstall: ${FAILED[*]}"
fi
echo "[OK] Selesai. Lain kali cukup ketik: vinztool"
sleep 2
exec bash "$SCRIPT_DIR/launcher.sh"
