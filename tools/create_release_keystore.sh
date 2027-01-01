#!/usr/bin/env bash
# Legt den Release-Keystore für die Android-App an.
#
# Aufruf:
#   FILL_KEYSTORE="$HOME/.config/fill/fill-release.keystore" \
#   FILL_KEYSTORE_PASSWORD="…" \
#   tools/create_release_keystore.sh
#
# Ohne FILL_KEYSTORE_PASSWORD fragt das Skript interaktiv und verdeckt.
# Die Datei wird mit chmod 600 angelegt. Keystore + Passwort sichern!
# Geht der Keystore verloren, sind keine Play-Store-Updates mehr möglich.

set -euo pipefail

OUT="${FILL_KEYSTORE:-$HOME/.config/fill/fill-release.keystore}"
ALIAS="${FILL_KEYSTORE_USER:-fill}"
DNAME="${FILL_KEYSTORE_DNAME:-CN=Fill, OU=Fill, O=Fill, C=DE}"
KEYTOOL="${KEYTOOL:-}"

if [ -e "$OUT" ]; then
  echo "Keystore existiert bereits: $OUT" >&2
  echo "Zum Neu-Anlegen zuerst die alte Datei sichern und entfernen." >&2
  exit 65
fi

if [ -z "$KEYTOOL" ]; then
  KEYTOOL="$(command -v keytool || true)"
fi
if [ -z "$KEYTOOL" ] && [ -n "${JAVA_HOME:-}" ] && [ -x "$JAVA_HOME/bin/keytool" ]; then
  KEYTOOL="$JAVA_HOME/bin/keytool"
fi
if [ -z "$KEYTOOL" ] || [ ! -x "$KEYTOOL" ]; then
  echo "keytool nicht gefunden. JDK installieren oder JAVA_HOME setzen." >&2
  exit 69
fi

if [ -z "${FILL_KEYSTORE_PASSWORD:-}" ]; then
  read -r -s -p "Passwort für den Release-Keystore: " FILL_KEYSTORE_PASSWORD
  echo
  read -r -s -p "Passwort wiederholen: " CONFIRM_PASSWORD
  echo
  if [ "$FILL_KEYSTORE_PASSWORD" != "$CONFIRM_PASSWORD" ]; then
    echo "Passwörter stimmen nicht überein." >&2
    exit 64
  fi
fi
if [ ${#FILL_KEYSTORE_PASSWORD} -lt 12 ]; then
  echo "Das Passwort muss mindestens 12 Zeichen lang sein." >&2
  exit 64
fi
export FILL_KEYSTORE_PASSWORD

mkdir -p "$(dirname "$OUT")"
"$KEYTOOL" -genkeypair -v \
  -keystore "$OUT" \
  -storetype PKCS12 \
  -alias "$ALIAS" \
  -keyalg RSA \
  -keysize 4096 \
  -validity 36500 \
  -storepass:env FILL_KEYSTORE_PASSWORD \
  -keypass:env FILL_KEYSTORE_PASSWORD \
  -dname "$DNAME"

chmod 600 "$OUT"

echo
echo "Keystore:  $OUT"
echo "Alias:     $ALIAS"
echo "Gültig:    100 Jahre"
echo
echo "Jetzt sichern: Keystore-Datei, Passwort und Alias."
"$KEYTOOL" -list -v -keystore "$OUT" -storepass:env FILL_KEYSTORE_PASSWORD | grep -E "Aliasname|SHA256|Gültig bis|Valid from" || true
