#!/usr/bin/env bash
# Control Brasil: sets the app name inside the hbb_common submodule (it is a separate repository,
# so the change is applied at build time). The name must have only letters, numbers and hyphens:
# it becomes the Windows service name, the config folder and the link scheme.
set -euo pipefail
APP_NAME="ControlBrasilSuporte"
CONFIG="libs/hbb_common/src/config.rs"

grep -q 'APP_NAME: RwLock<String> = RwLock::new("RustDesk".to_owned());' "$CONFIG"
sed -i "s/APP_NAME: RwLock<String> = RwLock::new(\"RustDesk\".to_owned());/APP_NAME: RwLock<String> = RwLock::new(\"$APP_NAME\".to_owned());/" "$CONFIG"
grep -n "APP_NAME: RwLock" "$CONFIG"
grep -q "RwLock::new(\"$APP_NAME\"" "$CONFIG"
echo "App name set to $APP_NAME"

# Client version: only receives connections (the window shows just the logo, the ID and the
# password; no "control a remote computer" panel). Same as the Pro generator's "incoming only".
HARD='pub static ref HARD_SETTINGS: RwLock<HashMap<String, String>> = Default::default();'
grep -qF "$HARD" "$CONFIG"
sed -i 's/pub static ref HARD_SETTINGS: RwLock<HashMap<String, String>> = Default::default();/pub static ref HARD_SETTINGS: RwLock<HashMap<String, String>> = RwLock::new(HashMap::from([("conn-type".to_owned(), "incoming".to_owned())]));/' "$CONFIG"
grep -n "HARD_SETTINGS: RwLock" "$CONFIG"
grep -q '"conn-type".to_owned(), "incoming"' "$CONFIG"
echo "Incoming-only mode set"
