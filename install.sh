#!/data/data/com.termux/files/usr/bin/bash
# =====================================================
#  VinzTool Installer - Termux + Kali (proot-distro)
#  - Mencoba install DUA distro: "kali-rolling" (ringan, untuk HP)
#    dan "kali" (kalau tersedia di sumbernya). Kalau salah satu
#    gagal, yang lain tetap lanjut, instalasi tidak berhenti total.
#  - Setelah instalasi tool selesai, otomatis langsung masuk ke
#    menu tool (tanpa perlu ketik "vinztool" secara terpisah).
# =====================================================

echo "[*] Update Termux & install paket dasar..."
pkg update -y && pkg upgrade -y
pkg install -y proot-distro wget curl git

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PD_ROOTFS_BASE="$PREFIX/var/lib/proot-distro/installed-rootfs"

# Distro yang dicoba, berurutan. kali-rolling diutamakan untuk HP (lebih ringan).
DISTROS_TO_TRY=("kali-rolling" "kali")
INSTALLED_DISTROS=()

for distro in "${DISTROS_TO_TRY[@]}"; do
    echo ""
    echo "=== Mencoba install distro: $distro ==="
    if proot-distro list 2>/dev/null | grep -q "\* *${distro}\b"; then
        echo "[*] '$distro' sudah terinstall sebelumnya, skip install ulang."
        INSTALLED_DISTROS+=("$distro")
        continue
    fi

    if proot-distro install "$distro"; then
        echo "[OK] '$distro' berhasil diinstall."
        INSTALLED_DISTROS+=("$distro")
    else
        echo "[GAGAL] '$distro' gagal diinstall (lanjut ke distro berikutnya kalau ada)."
        echo "        Kalau errornya 'Unauthorized ... does not exist or is a private image',"
        echo "        itu masalah umum di proot-distro saat ini (pembatasan pull anonim Docker Hub)."
        echo "        Coba lagi nanti, update proot-distro, atau set:"
        echo "        export PD_DOCKER_AUTH=username_dockerhub:password_dockerhub"
    fi
done

if [[ ${#INSTALLED_DISTROS[@]} -eq 0 ]]; then
    echo ""
    echo "[FATAL] Tidak ada satupun distro (kali-rolling / kali) yang berhasil diinstall."
    echo "        Perbaiki dulu masalah di atas, lalu jalankan ulang: bash install.sh"
    exit 1
fi

echo ""
echo "[*] Distro yang tersedia: ${INSTALLED_DISTROS[*]}"

install_tools_in() {
    local distro="$1"
    echo ""
    echo "=== Install semua tool DI DALAM '$distro' (bisa lama) ==="
    proot-distro login "$distro" -- bash -c '
set -e
apt update && apt upgrade -y

echo "[*] Install dependency dasar..."
apt install -y figlet toilet lolcat python3 python3-pip git curl wget build-essential

echo "[*] Install tool dari repo..."
apt install -y \
    nmap \
    masscan \
    john \
    hydra \
    hashcat \
    ffuf \
    nikto \
    whatweb \
    wpscan \
    sqlmap \
    aircrack-ng \
    bettercap \
    tshark \
    set \
    || true

echo "[*] Install Nuclei (lewat go)..."
apt install -y golang-go || true
if ! command -v nuclei >/dev/null 2>&1; then
    go install -v github.com/projectdiscovery/nuclei/v3/cmd/nuclei@latest || true
    cp ~/go/bin/nuclei /usr/local/bin/ 2>/dev/null || true
fi

echo "[*] Install NetExec (pip)..."
pip3 install --break-system-packages netexec || pipx install netexec || true

echo "[*] Selesai install semua tool di distro ini."
'
}

copy_launcher_to() {
    local distro="$1"
    local target_dir="${PD_ROOTFS_BASE}/${distro}/root/vinztool"
    mkdir -p "$target_dir"
    cp "${SCRIPT_DIR}/launcher.sh" "${target_dir}/launcher.sh"
    chmod +x "${target_dir}/launcher.sh"
}

for distro in "${INSTALLED_DISTROS[@]}"; do
    install_tools_in "$distro"
    copy_launcher_to "$distro"
done

# Pilih distro default untuk perintah "vinztool": prioritaskan kali-rolling (ringan, cocok HP)
DEFAULT_DISTRO="${INSTALLED_DISTROS[0]}"
for distro in "${INSTALLED_DISTROS[@]}"; do
    if [[ "$distro" == "kali-rolling" ]]; then
        DEFAULT_DISTRO="kali-rolling"
        break
    fi
done

echo ""
echo "[*] Memasang perintah pintas \"vinztool\" (default: $DEFAULT_DISTRO)..."
mkdir -p "$PREFIX/bin"
cat > "$PREFIX/bin/vinztool" <<EOF
#!/data/data/com.termux/files/usr/bin/bash
proot-distro login "$DEFAULT_DISTRO" -- bash /root/vinztool/launcher.sh
EOF
chmod +x "$PREFIX/bin/vinztool"

# Kalau lebih dari satu distro terinstall, buat juga perintah khusus per-distro
if [[ ${#INSTALLED_DISTROS[@]} -gt 1 ]]; then
    for distro in "${INSTALLED_DISTROS[@]}"; do
        cmd_name="vinztool-${distro}"
        cat > "$PREFIX/bin/$cmd_name" <<EOF
#!/data/data/com.termux/files/usr/bin/bash
proot-distro login "$distro" -- bash /root/vinztool/launcher.sh
EOF
        chmod +x "$PREFIX/bin/$cmd_name"
    done
fi

echo ""
echo "=========================================="
echo " INSTALASI SELESAI."
echo " Distro terinstall : ${INSTALLED_DISTROS[*]}"
echo " Default           : $DEFAULT_DISTRO"
echo " Lain kali tinggal ketik: vinztool"
if [[ ${#INSTALLED_DISTROS[@]} -gt 1 ]]; then
    echo " (atau pilih distro tertentu, misalnya: vinztool-${INSTALLED_DISTROS[1]})"
fi
echo " Sekarang langsung masuk ke menu tool..."
echo "=========================================="
sleep 2

# Langsung masuk ke tool begitu instalasi selesai, tanpa perlu ketik "vinztool" lagi
proot-distro login "$DEFAULT_DISTRO" -- bash /root/vinztool/launcher.sh
