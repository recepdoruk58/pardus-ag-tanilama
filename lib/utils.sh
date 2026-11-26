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
