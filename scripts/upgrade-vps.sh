#!/usr/bin/env bash
set -Eeuo pipefail
umask 077
SOURCE=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
DEST="$HOME/donut-manager"
[[ $(id -u) != 0 && "$SOURCE" != "$DEST" && -x "$DEST/.runtime/node/bin/node" ]] || { echo 'Use a separate 4.1 extraction, as the normal Ubuntu user.' >&2; exit 1; }
export PATH="$DEST/.runtime/node/bin:$PATH"
node - "$DEST/package.json" "$SOURCE/package.json" <<'JS'
const a=require('node:assert/strict'),old=require(process.argv[2]),next=require(process.argv[3]);a.ok(['4.0.0','4.1.0'].includes(old.version),'Requires installed 4.0 or 4.1');a.equal(next.version,'4.1.0');for(const k of ['dependencies','overrides','engines'])a.deepEqual(old[k],next[k],k+' differs');
JS
[[ $# -eq 0 || ( $# -eq 1 && $1 == --check-only ) ]] || exit 2
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
cp -a "$SOURCE/"{src,public,scripts,tests,package.json} "$WORK/"
(cd "$WORK" && node --test)
ln -s "$DEST/.runtime" "$WORK/.runtime"
(cd "$WORK" && node scripts/check-bedrock.js)
if [[ ${1:-} == --check-only ]]; then echo 'Checks passed. No live files or services changed.'; exit 0; fi
systemctl is-active --quiet donut-manager.service || { echo 'Dashboard service not active; no changes made.'; exit 1; }
# Probe the exact permitted operations without requiring sudo -v. No password bypass.
sudo -n -l systemctl restart donut-manager.service >/dev/null
sudo -n -l systemctl restart 'dmvpn-worker@*.service' >/dev/null
BACKUP=$(mktemp -d "$HOME/donut-v41-backup-XXXXXX")
files=(package.json src/bedrock.js src/bedrock-input.js src/manager.js src/game-menu.js src/vpn-controller.js src/vpn-worker.js src/server.js src/termux-lan.js public/app.js public/index.html scripts/check-bedrock.js scripts/upgrade-vps.sh tests/bedrock.test.js tests/bedrock-input.test.js tests/isolated-vpn.test.js tests/browser-bedrock-menu.py README.md TESTING.md INSTALL_4.1.txt)
for f in "${files[@]}"; do
 [[ -f "$SOURCE/$f" && ! -L "$SOURCE/$f" ]] || { echo "Missing source: $f"; exit 1; }
 if [[ -e "$DEST/$f" ]]; then [[ -f "$DEST/$f" && ! -L "$DEST/$f" ]] || exit 1; mkdir -p "$BACKUP/$(dirname "$f")"; cp -a "$DEST/$f" "$BACKUP/$f"; fi
done
if [[ -f "$DEST/.runtime/deps.sha256" ]]; then cp -a "$DEST/.runtime/deps.sha256" "$BACKUP/deps.sha256"; fi
oldhash=$(sha256sum "$DEST/package.json" | awk '{print $1}')
rollback(){
 rc=$?; trap - ERR; set +e
 for f in "${files[@]}"; do if [[ -f "$BACKUP/$f" ]]; then cp -a "$BACKUP/$f" "$DEST/$f"; else rm -f "$DEST/$f"; fi; done
 if [[ -f "$BACKUP/deps.sha256" ]]; then cp -a "$BACKUP/deps.sha256" "$DEST/.runtime/deps.sha256"; fi
 sudo -n systemctl restart donut-manager.service; sudo -n systemctl restart 'dmvpn-worker@*.service'
 echo "Upgrade failed; restored source from $BACKUP. Check service status." >&2; exit "$rc"
}
trap rollback ERR
for f in "${files[@]}"; do cp -a "$SOURCE/$f" "$DEST/$f"; done
if [[ -f "$BACKUP/deps.sha256" && $(cat "$BACKUP/deps.sha256") == "$oldhash" ]]; then sha256sum "$DEST/package.json" | awk '{print $1}' > "$DEST/.runtime/deps.sha256"; fi
sudo -n systemctl restart donut-manager.service
sudo -n systemctl restart 'dmvpn-worker@*.service'
 sleep 3
systemctl is-active --quiet donut-manager.service
trap - ERR
printf '4.1 installed. Source backup: %s\nSaved accounts, password, auth and VPN settings retained. Start bots manually.\n' "$BACKUP"
