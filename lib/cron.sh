#!/usr/bin/env bash
# Cron ile zamanlama işlevleri

CRON_ETIKET="# ag-tanilama-raporu"

# Raporu zamanlayan satırı crontab'a ekler,zaten varsa eklemez.
cron_ekle() {
    bagimlilik_kontrol zorunlu crontab || return 1
    if crontab -l 2>/dev/null | grep -qF "$CRON_ETIKET"; then
        uyari "Cron görevi zaten ekli"
        return 0
    fi
    local satir="$CRON_SIKLIGI PATH=/usr/sbin:/usr/bin:/sbin:/bin $BETIK_DIZINI/ag_tanilama.sh --rapor >> $LOG_DOSYASI 2>&1 $CRON_ETIKET"
    if ( crontab -l 2>/dev/null; echo "$satir" ) | crontab - 2>> "$LOG_DOSYASI"; then
        log "BILGI" "Cron görevi eklendi: $CRON_SIKLIGI"
        echo "Cron görevi eklendi: $CRON_SIKLIGI"
    else
        hata "Cron görevi eklenemedi"
        return 1
    fi
}

# Yalnızca etiketli satırı siler, diğer görevlere dokunmaz
cron_kaldir() {
    bagimlilik_kontrol zorunlu crontab || return 1
    if ! crontab -l 2>/dev/null | grep -qF "$CRON_ETIKET"; then
        uyari "Kaldırılacak cron görevi bulunamadı"
        return 0
    fi
    if crontab -l 2>/dev/null | grep -vF "$CRON_ETIKET" | crontab - 2>> "$LOG_DOSYASI"; then
        log "BILGI" "Cron görevi kaldırıldı"
        echo "Cron görevi kaldırıldı"
    else
        hata "Cron görevi kaldırılamadı"
        return 1
    fi
}
