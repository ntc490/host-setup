#!/usr/bin/env bash
# Kanata keyboard remapper (home-row mods). Installs kanata from the AUR, drops
# kanata.linux.kbd at /etc/kanata.kbd, installs a systemd unit pointing at it, and
# enables the service. The config and unit live in install/kanata/ next to this
# script. (Currently AUR-only, so Arch-only; cross-distro install is TODO.)
source "$(dirname "$0")/../lib/common.sh"

HERE="$(cd "$(dirname "$0")" && pwd)"

# kanata is AUR-only; aur_install builds it with makepkg (no-op if present).
aur_install kanata

# One config for every Linux machine: install/kanata/kanata.linux.kbd pins
# kanata to the built-in i8042 (PS/2) keyboard via linux-dev, so an external
# keyboard is left alone. kanata.macos.kbd is the macOS twin (run by hand).
config="$HERE/kanata/kanata.linux.kbd"
kbd_dev="$(sed -n 's/^ *linux-dev  *//p' "$config")"
[ -e "$kbd_dev" ] || warn "kanata: $kbd_dev not found; edit linux-dev in $config (see ls /dev/input/by-path/)"

# install_system_file is a no-op when unchanged, so re-runs are quiet.
install_system_file "$config"                     /etc/kanata.kbd
install_system_file "$HERE/kanata/kanata.service" /etc/systemd/system/kanata.service
# Left over from the old split config (kanata.kbd + an included common file).
if [ -e /etc/kanata-common.kbd ]; then $SUDO rm -f /etc/kanata-common.kbd; fi

if command -v systemctl >/dev/null 2>&1; then
    log "Enabling kanata.service"
    $SUDO systemctl daemon-reload
    $SUDO systemctl enable --now kanata.service
else
    warn "systemctl not available; enable kanata.service manually"
fi
