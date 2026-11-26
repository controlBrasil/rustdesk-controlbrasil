#!/usr/bin/env bash
# Control Brasil: sets the app name inside the hbb_common submodule (it is a separate repository,
# so the change is applied at build time). The name must have only letters, numbers and hyphens:
# it becomes the Windows service name, the config folder and the link scheme.
#
#   bash cb/branding.sh cliente  -> ControlBrasilSuporte: only receives connections (window with
#                                   just the logo, the ID and the password), for the customers.
#   bash cb/branding.sh tecnico  -> ControlBrasilTecnico: full window, for the Control Brasil team.
set -euo pipefail
VARIANT="${1:-cliente}"
CONFIG="libs/hbb_common/src/config.rs"
case "$VARIANT" in
  cliente) APP_NAME="ControlBrasilSuporte" ;;
  tecnico) APP_NAME="ControlBrasilTecnico" ;;
  *) echo "Variante desconhecida: $VARIANT"; exit 1 ;;
esac

grep -q 'APP_NAME: RwLock<String> = RwLock::new("RustDesk".to_owned());' "$CONFIG"
sed -i "s/APP_NAME: RwLock<String> = RwLock::new(\"RustDesk\".to_owned());/APP_NAME: RwLock<String> = RwLock::new(\"$APP_NAME\".to_owned());/" "$CONFIG"
grep -n "APP_NAME: RwLock" "$CONFIG"
grep -q "RwLock::new(\"$APP_NAME\"" "$CONFIG"
echo "App name set to $APP_NAME"

if [ "$VARIANT" = cliente ]; then
  # Same as the Pro generator's "incoming only": no "control a remote computer" panel.
  HARD='pub static ref HARD_SETTINGS: RwLock<HashMap<String, String>> = Default::default();'
  grep -qF "$HARD" "$CONFIG"
  sed -i 's/pub static ref HARD_SETTINGS: RwLock<HashMap<String, String>> = Default::default();/pub static ref HARD_SETTINGS: RwLock<HashMap<String, String>> = RwLock::new(HashMap::from([("conn-type".to_owned(), "incoming".to_owned())]));/' "$CONFIG"
  grep -n "HARD_SETTINGS: RwLock" "$CONFIG"
  grep -q '"conn-type".to_owned(), "incoming"' "$CONFIG"
  echo "Incoming-only mode set"
fi
