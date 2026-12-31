#!/data/data/com.termux/files/usr/bin/bash
# =====================================================
#  VinzTool Installer - Termux + Kali (proot-distro)
#  Menyiapkan Kali Linux + semua tool pentest di dalamnya
# =====================================================

set -e

echo "[*] Update Termux & install paket dasar..."
pkg update -y && pkg upgrade -y
pkg install -y proot-distro wget curl git

echo "[*] Install Kali Linux (kali-rolling) via proot-distro..."
if ! proot-distro list | grep -q "kali.*installed"; then
    proot-distro install kali
else
    echo "[*] Kali sudah terinstall, skip install ulang."
fi

echo "[*] Menyalin launcher.sh ke dalam Kali..."
mkdir -p ~/vinztool
cp "$(dirname "$0")/launcher.sh" ~/vinztool/launcher.sh

echo "[*] Menjalankan instalasi tool DI DALAM Kali (butuh waktu lama)..."
proot-distro login kali -- bash -c '
set -e
apt update && apt upgrade -y

echo "[*] Install dependency dasar..."
apt install -y figlet toilet lolcat python3 python3-pip git curl wget build-essential

echo "[*] Install tool dari repo Kali..."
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

echo "[*] Install Nuclei (lewat go, karena nuclei tidak selalu ada di repo apt)..."
apt install -y golang-go || true
if ! command -v nuclei >/dev/null 2>&1; then
    go install -v github.com/projectdiscovery/nuclei/v3/cmd/nuclei@latest || true
    cp ~/go/bin/nuclei /usr/local/bin/ 2>/dev/null || true
fi

echo "[*] Install NetExec (pip, pengganti CrackMapExec)..."
pip3 install --break-system-packages netexec || pipx install netexec || true

echo "[*] Selesai install semua tool."
'

echo "[*] Memasang perintah pintas: ketik \"vinztool\" dari Termux untuk langsung masuk Kali + menu."
mkdir -p "$PREFIX/bin"
cat > "$PREFIX/bin/vinztool" <<'EOF'
#!/data/data/com.termux/files/usr/bin/bash
proot-distro login kali --shared-tmp -- bash /root/vinztool/launcher.sh
EOF
chmod +x "$PREFIX/bin/vinztool"

echo ""
echo "=========================================="
echo " INSTALASI SELESAI."
echo " Ketik: vinztool"
echo " untuk masuk Kali + buka menu tool."
echo "=========================================="
