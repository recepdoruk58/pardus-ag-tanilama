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

# Veri katmanı: her hedef için "ping|host|durum|detay" kaydı üretir
ping_topla() {
    bagimlilik_kontrol zorunlu ping || return 1
    local hedef host cikti kayip ort
    for hedef in "${HEDEFLER[@]}"; do
        host=$(hedef_host "$hedef")
        # LC_ALL=C: Türkçe ortamda çıktı metni çevrilmesin, ayrıştırma bozulmasın
        if cikti=$(LC_ALL=C ping -c "$PING_PAKET_SAYISI" -W "$ZAMAN_ASIMI_SN" "$host" 2>> "$LOG_DOSYASI"); then
            kayip=$(echo "$cikti" | grep -oE '[0-9.]+% packet loss' | cut -d' ' -f1)
            ort=$(echo "$cikti" | awk -F'/' '/^rtt/ {print $5}')
            echo "ping|$host|BASARILI|kayip=$kayip ort=${ort}ms"
            log "BILGI" "ping $host başarılı"
        else
            echo "ping|$host|BASARISIZ|ulaşılamadı"
            log "UYARI" "ping $host başarısız"
        fi
    done
}

# Veri katmanı: her hedef için "dns|host|durum|detay" kaydı üretir
dns_topla() {
    bagimlilik_kontrol zorunlu dig || return 1
    local hedef host cikti ip sure
    for hedef in "${HEDEFLER[@]}"; do
        host=$(hedef_host "$hedef")
        # Hedef zaten bir IP adresiyse çözümleme yapılmaz
        if [[ "$host" =~ ^[0-9.]+$ ]]; then
            echo "dns|$host|ATLANDI|IP adresi, çözümleme gerekmez"
            continue
        fi
        cikti=$(LC_ALL=C dig +time="$ZAMAN_ASIMI_SN" +tries=1 "$host" A 2>> "$LOG_DOSYASI")
        ip=$(echo "$cikti" | awk '$4 == "A" {print $5; exit}')
        sure=$(echo "$cikti" | awk '/Query time/ {print $4}')
        if [[ -n "$ip" ]]; then
            echo "dns|$host|BASARILI|ip=$ip sure=${sure}ms"
            log "BILGI" "dns $host çözüldü: $ip"
        else
            echo "dns|$host|BASARISIZ|isim çözülemedi"
            log "UYARI" "dns $host çözülemedi"
        fi
    done
}

# Veri katmanı: her hedef için "port|host:port|durum|detay" kaydı üretir
port_topla() {
    bagimlilik_kontrol zorunlu nc || return 1
    local hedef host port cikti
    for hedef in "${HEDEFLER[@]}"; do
        host=$(hedef_host "$hedef")
        port=$(hedef_port "$hedef")
        if cikti=$(LC_ALL=C nc -zv -w "$ZAMAN_ASIMI_SN" "$host" "$port" 2>&1); then
            echo "port|$hedef|ACIK|bağlantı kuruldu"
            log "BILGI" "port $hedef açık"
        elif echo "$cikti" | grep -qi 'refused'; then
            echo "port|$hedef|KAPALI|bağlantı reddedildi"
            log "UYARI" "port $hedef kapalı"
        else
            echo "port|$hedef|ZAMAN ASIMI|yanıt yok (güvenlik duvarı olabilir)"
            log "UYARI" "port $hedef zaman aşımı: $cikti"
        fi
    done
}

# Veri katmanı: dinlenen her port için "dinle|tür/adres:port|DINLIYOR|program" kaydı üretir
dinleyen_topla() {
    bagimlilik_kontrol zorunlu ss || return 1
    (( EUID != 0 )) && uyari "Program adları için root gerekir (sudo ile çalıştırın)"
    ss -H -tulpn 2>> "$LOG_DOSYASI" | awk -v OFS='|' '{
        prog = "bilinmiyor"
        if (match($0, /\(\("[^"]+"/)) prog = substr($0, RSTART + 3, RLENGTH - 4)
        print "dinle", $1 "/" $5, "DINLIYOR", prog
    }'
}

# Tüm kontrolleri çalıştırıp kayıtları tek akışta verir
tum_kayitlar_topla() {
    ping_topla
    dns_topla
    port_topla
}

# Stdin'deki kayıtlardan tek satırlık özet üretir (ATLANDI sayılmaz)
ozet_uret() {
    awk -F'|' '
        $3 == "BASARILI" || $3 == "ACIK" {ok++}
        $3 == "BASARISIZ" || $3 == "KAPALI" || $3 == "ZAMAN ASIMI" {fail++}
        END {printf "Toplam kontrol: %d | Başarılı: %d | Başarısız: %d\n", ok+fail, ok, fail}'
}

# Raporu RAPOR_DIZINI altına tarihli dosya olarak yazar ve ekrana basar
rapor_uret() {
    mkdir -p "$RAPOR_DIZINI" 2>> "$LOG_DOSYASI" || { hata "Rapor dizini oluşturulamadı: $RAPOR_DIZINI"; return 1; }
    local dosya kayitlar
    dosya="$RAPOR_DIZINI/rapor_$(date +%Y%m%d_%H%M%S).txt"
    kayitlar=$(tum_kayitlar_topla)

    {
        echo "Pardus Ağ Tanılama Raporu - $(date '+%F %T')"
        echo "Makine: $(hostname)"
        echo "----------------------------------------"
        echo "$kayitlar" | tablo_yazdir
        echo "----------------------------------------"
        echo "$kayitlar" | ozet_uret
    } > "$dosya" 2>> "$LOG_DOSYASI" || { hata "Rapor yazılamadı: $dosya"; return 1; }

    log "BILGI" "Rapor oluşturuldu: $dosya"
    cat "$dosya"
}

# Sunum katmanı: kayıtları tablo olarak yazdıran sarmalayıcılar (CLI, TUI ve GUI ortak kullanır)
ping_tablo()     { ping_topla | tablo_yazdir; }
dns_tablo()      { dns_topla | tablo_yazdir; }
port_tablo()     { port_topla | tablo_yazdir; }
dinleyen_tablo() { dinleyen_topla | tablo_yazdir; }

# IP bilgisi ve tüm kontrol tabloları (CLI kipinin çıktısı)
tam_tanilama() {
    ip_bilgisi
    echo
    tum_kayitlar_topla | tablo_yazdir
}
