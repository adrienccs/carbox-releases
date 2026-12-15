#!/system/bin/sh
# Donne à Carbox tous ses droits (à lancer une fois dans LADB) :
#   curl -sL https://raw.githubusercontent.com/adrienccs/carbox-releases/main/acces.sh | sh
PKG=fr.adrien.carbox
if ! pm list packages | grep -q "package:$PKG\$"; then echo "Carbox n'est pas installé."; exit 1; fi

cmd notification allow_listener $PKG/$PKG.MediaListener && echo "OK  lecteur (notifications)"
appops set $PKG SYSTEM_ALERT_WINDOW allow && echo "OK  barre par-dessus les applis"
pm grant $PKG android.permission.WRITE_SECURE_SETTINGS && echo "OK  réactivation auto du mode accessibilité"
pm grant $PKG android.permission.BLUETOOTH_SCAN 2>/dev/null && pm grant $PKG android.permission.BLUETOOTH_CONNECT 2>/dev/null && echo "OK  Bluetooth (boîtier OBD)"
settings put secure enabled_accessibility_services $PKG/$PKG.CarboxA11y
settings put secure accessibility_enabled 1
echo "OK  mode accessibilité"

cmd overlay enable-exclusive --category com.android.internal.display.cutout.emulation.tall >/dev/null 2>&1 \
  || cmd overlay enable com.android.internal.display.cutout.emulation.tall >/dev/null 2>&1
cmd overlay list 2>/dev/null | grep -q "\[x\] com.android.internal.display.cutout.emulation.tall" && echo "OK  encoche haute (barre dans la bande du haut)" || echo "!!  encoche : à activer dans Options développeur > Encoche > Encoche haute"

sleep 2
echo
echo "Vérification : $(settings get secure enabled_accessibility_services)"
if dumpsys accessibility 2>/dev/null | grep -q "$PKG"; then echo "=> Mode accessibilité DÉMARRÉ"; else echo "=> Pas encore démarré : ouvre Carbox, ou Paramètres > Accessibilité > Carbox"; fi
am start -n $PKG/.MainActivity >/dev/null 2>&1
