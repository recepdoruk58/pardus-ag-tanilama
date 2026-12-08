#!/usr/bin/env bash
# Ortak yardımcı fonksiyonlar

LOG_DOSYASI="${LOG_DOSYASI:-$BETIK_DIZINI/logs/islem.log}"

# Tarih bilgisiyle log dosyasına ekler
log() {
    echo "[$1] $2 $(date '+%F %T')" >> "$LOG_DOSYASI"
}
# Hatayı ekrana ve log'a yazar
hata() {
    echo "HATA: $1" >&2
    log "HATA" "$1"
}

# "host:port" biçimindeki hedeften host ve port kısmını ayırır
hedef_host() { echo "${1%%:*}"; }
hedef_port() { echo "${1##*:}"; }

# Stdin'den gelen "tür|hedef|durum|detay" kayıtlarını hizalı tablo olarak yazdırır
tablo_yazdir() {
    while IFS='|' read -r tur hedef durum detay; do
        printf '%-8s %-24s %-11s %s\n' "$tur" "$hedef" "$durum" "$detay"
    done
}

# Uyarıyı ekrana ve log'a yazar
uyari() {
    echo "UYARI: $1" >&2
    log "UYARI" "$1"
}

# Verilen komutu çalıştırır, çıktısını (hatalar dahil) geçici dosyaya yazar, dosya yolunu verir
fonksiyon_ciktisi() {
    local gecici
    gecici=$(mktemp) || { hata "Geçici dosya oluşturulamadı"; return 1; }
    "$@" > "$gecici" 2>&1
    echo "$gecici"
}
