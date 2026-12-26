#!/system/bin/sh
# Carbox — nettoyage de l'espace pro (Island / Shelter) et retour à un seul utilisateur.
# Usage (dans LADB) : curl -sL https://raw.githubusercontent.com/adrienccs/carbox-releases/main/nettoyage.sh | sh

echo "== Utilisateurs avant =="
pm list users

# Supprime uniquement les espaces pro (jamais l'utilisateur 0)
for u in $(pm list users | grep -iE 'work|profil|island|shelter|managed' | grep -o 'UserInfo{[0-9]*' | cut -d'{' -f2); do
  if [ "$u" != "0" ]; then
    echo "Suppression de l'espace pro $u…"
    pm remove-user "$u"
  fi
done

echo "== Désinstallation d'Island / Shelter =="
for p in com.oasisfeng.island com.oasisfeng.island.fdroid net.typeblog.shelter; do
  pm uninstall "$p" >/dev/null 2>&1 && echo "désinstallé : $p"
done

echo "== Utilisateurs après =="
pm list users
echo "Terminé. Redémarre la voiture (coupe, verrouille, 2-3 min)."
