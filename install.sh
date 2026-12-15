#!/system/bin/sh
# Installe (ou réinstalle) Carbox et lui donne tous ses droits. Dans LADB :
#   curl -sL https://raw.githubusercontent.com/adrienccs/carbox-releases/main/install.sh | sh
PKG=fr.adrien.carbox
URL=https://github.com/adrienccs/carbox-releases/releases/latest/download/carbox.apk
TMP=/data/local/tmp/carbox.apk

echo "Téléchargement de Carbox…"
curl -sL -o "$TMP" "$URL" || { echo "Téléchargement impossible (Wi-Fi ?)"; exit 1; }
[ -s "$TMP" ] || { echo "Fichier vide : la version n'est pas encore publiée ?"; exit 1; }

R=$(pm install -r "$TMP" 2>&1)
case "$R" in
  *Success*) echo "OK  Carbox installé / mis à jour" ;;
  *UPDATE_INCOMPATIBLE*|*SIGNATURES*)
    echo "Nouvelle signature : on désinstalle l'ancienne version (réglages remis à zéro)…"
    pm uninstall $PKG >/dev/null 2>&1
    pm install "$TMP" 2>&1 | grep -q Success && echo "OK  Carbox réinstallé" || { echo "Échec de l'installation"; exit 1; } ;;
  *) echo "Échec : $R"; exit 1 ;;
esac
rm -f "$TMP"

cmd package set-home-activity $PKG/.MainActivity >/dev/null 2>&1 && echo "OK  Carbox est l'écran d'accueil"
appops set $PKG REQUEST_INSTALL_PACKAGES allow 2>/dev/null && echo "OK  mises à jour automatiques"
curl -sL https://raw.githubusercontent.com/adrienccs/carbox-releases/main/acces.sh | sh
