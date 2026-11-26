#!/usr/bin/env bash
# Control Brasil: sets the app name and the fixed options inside the hbb_common submodule (it is a
# separate repository, so the change is applied at build time). The name must have only letters,
# numbers and hyphens: it becomes the Windows service name, the config folder and the link scheme.
#
#   bash cb/branding.sh cliente  -> ControlBrasilSuporte, for the customers: only receives
#                                   connections (window with just the logo, the ID and the password)
#                                   and runs without installing (no install card).
#   bash cb/branding.sh tecnico  -> ControlBrasilTecnico, for the Control Brasil team: full window.
#
# Both hide the small "powered by RustDesk" line; the credits and the license stay in "About".
set -euo pipefail
VARIANT="${1:-cliente}"
CONFIG="libs/hbb_common/src/config.rs"
case "$VARIANT" in
  cliente)
    APP_NAME="ControlBrasilSuporte"
    HARD='("conn-type".to_owned(), "incoming".to_owned()), ("disable-installation".to_owned(), "Y".to_owned())'
    ;;
  tecnico)
    APP_NAME="ControlBrasilTecnico"
    HARD=''
    ;;
  *) echo "Variante desconhecida: $VARIANT"; exit 1 ;;
esac
BUILTIN='("hide-powered-by-me".to_owned(), "Y".to_owned())'

# Replaces one exact line of config.rs, failing loudly if upstream changed it.
replace() {
  local old="$1" new="$2"
  grep -qF "$old" "$CONFIG" || { echo "Não achei no config.rs: $old"; exit 1; }
  OLD="$old" NEW="$new" perl -pi -e 's/\Q$ENV{OLD}\E/$ENV{NEW}/' "$CONFIG"
  grep -qF "$new" "$CONFIG"
}

replace 'pub static ref APP_NAME: RwLock<String> = RwLock::new("RustDesk".to_owned());' \
        "pub static ref APP_NAME: RwLock<String> = RwLock::new(\"$APP_NAME\".to_owned());"
replace 'pub static ref BUILTIN_SETTINGS: RwLock<HashMap<String, String>> = Default::default();' \
        "pub static ref BUILTIN_SETTINGS: RwLock<HashMap<String, String>> = RwLock::new(HashMap::from([$BUILTIN]));"
if [ -n "$HARD" ]; then
  replace 'pub static ref HARD_SETTINGS: RwLock<HashMap<String, String>> = Default::default();' \
          "pub static ref HARD_SETTINGS: RwLock<HashMap<String, String>> = RwLock::new(HashMap::from([$HARD]));"
fi
grep -n "APP_NAME: RwLock\|BUILTIN_SETTINGS: RwLock\|HARD_SETTINGS: RwLock" "$CONFIG"
echo "Variante $VARIANT pronta ($APP_NAME)"
