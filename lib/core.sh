#!/usr/bin/env bash
# Ağ tanılama işlevleri

# Kullanım: bagimlilik_kontrol <zorunlu|istege_bagli> komut...
# Eksik komut varsa 1 döner; zorunluysa hata, değilse yalnızca uyarı loglar.
bagimlilik_kontrol() {
    local seviye="$1"; shift
    local eksik=()
    for komut in "$@"; do
        command -v "$komut" > /dev/null 2>> "$LOG_DOSYASI" || eksik+=("$komut")
    done

    (( ${#eksik[@]} == 0 )) && return 0

    if [[ "$seviye" == "zorunlu" ]]; then
        hata "Zorunlu bağımlılık eksik: ${eksik[*]}"
    else
        log "UYARI" "İsteğe bağlı bağımlılık eksik: ${eksik[*]}"
    fi
    return 1
}
# IP, ağ geçidi ve DNS bilgisini gösterir
# Veri katmanı: ekrana değil, anahtar=değer satırları üretir
ip_bilgisi_topla() {
    bagimlilik_kontrol zorunlu ip || return 1
    log "BILGI" "ip_bilgisi_topla çalıştırıldı"

    ip -4 -brief addr 2>> "$LOG_DOSYASI" | awk '{print "ip_" $1 "=" $3}'

    local gecit dns
    gecit=$(ip route | grep '^default' | awk '{print $3}' | head -n1)
    [[ -z "$gecit" ]] && log "UYARI" "Varsayılan ağ geçidi bulunamadı"
    echo "gecit=${gecit:-yok}"

    dns=$(grep '^nameserver' /etc/resolv.conf 2>> "$LOG_DOSYASI" | awk '{print $2}')
    if [[ "$dns" == "127.0.0.53" ]] && command -v resolvectl > /dev/null; then
        dns=$(resolvectl status 2>> "$LOG_DOSYASI" | awk '/DNS Servers/ {for (i=3; i<=NF; i++) print $i}' | sort -u)
    fi
    [[ -z "$dns" ]] && log "UYARI" "DNS sunucusu bulunamadı"
    echo "dns=$(echo "${dns:-yok}" | tr '\n' ' ')"
}

# Sunum katmanı (CLI): veriyi tablo olarak yazdırır
ip_bilgisi() {
    ip_bilgisi_topla | while IFS='=' read -r anahtar deger; do
        printf '%-16s %s\n' "$anahtar" "$deger"
    done
}
