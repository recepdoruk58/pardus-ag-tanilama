#!/usr/bin/env bash
# whiptail terminal arayüzü: işlemler core.sh ve cron.sh fonksiyonlarını çağırır

# Verilen fonksiyonun çıktısını (hata mesajları dahil) kaydırılabilir kutuda gösterir
tui_goster() {
    local gecici
    gecici=$(mktemp) || { hata "Geçici dosya oluşturulamadı"; return 1; }
    whiptail --title "Pardus Ağ Tanılama" --infobox "Çalışıyor, lütfen bekleyin..." 6 40
    "$@" > "$gecici" 2>&1
    whiptail --title "Pardus Ağ Tanılama" --scrolltext --textbox "$gecici" 24 90
    rm -f "$gecici"
}

# Ana menü döngüsü: İptal veya Esc ile çıkar
tui_baslat() {
    bagimlilik_kontrol zorunlu whiptail || return 1
    local secim
    while true; do
        secim=$(whiptail --title "Pardus Ağ Tanılama" --menu "Bir işlem seçin:" 20 64 10 \
            1 "IP, ağ geçidi ve DNS bilgisi" \
            2 "Ping kontrolü" \
            3 "DNS çözümleme" \
            4 "Port kontrolü" \
            5 "Dinlenen portlar" \
            6 "Tam tanılama" \
            7 "Rapor üret" \
            8 "Cron görevi ekle" \
            9 "Cron görevi kaldır" \
            0 "Çıkış" 3>&1 1>&2 2>&3) || break
        case "$secim" in
            1) tui_goster ip_bilgisi ;;
            2) tui_goster ping_tablo ;;
            3) tui_goster dns_tablo ;;
            4) tui_goster port_tablo ;;
            5) tui_goster dinleyen_tablo ;;
            6) tui_goster tam_tanilama ;;
            7) tui_goster rapor_uret ;;
            8) tui_goster cron_ekle ;;
            9) tui_goster cron_kaldir ;;
            0) break ;;
        esac
    done
    log "BILGI" "TUI kapatıldı"
}
