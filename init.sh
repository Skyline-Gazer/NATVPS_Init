#!/bin/sh
# NATVPS_Init: interactive fresh install for Alpine Linux / OpenRC.
set -eu
umask 077

BIN=/usr/local/bin/xray
CONF=/etc/xray
SERVICE=/etc/init.d/xray
CLIENT=/root/xray-client.txt
LOCK=/run/natvps-init.lock

die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }
usage() {
    cat <<'EOF'
Usage: sh init.sh [install|status|link|--help]
  install   Interactive fresh installation (default, root + terminal)
  status    Show Xray version, OpenRC status and TCP listeners
  link      Print the private VLESS import URL (root only)
  --help    Show this help
EOF
}
[ "$#" -le 1 ] || { usage >&2; exit 2; }
case "$#" in 0) set -- install ;; esac
case "$1" in
    -h|--help|help) usage; exit 0 ;;
    status)
        "$BIN" version
        rc-service xray status
        netstat -lnt
        exit 0 ;;
    link)
        [ "$(id -u)" = 0 ] || die "Run as root."
        cat "$CLIENT"
        exit 0 ;;
    install) ;;
    *) usage >&2; exit 2 ;;
esac

[ "$(id -u)" = 0 ] || die "Run as root."
[ -f /etc/alpine-release ] || die "Alpine Linux is required."
command -v rc-service >/dev/null && command -v rc-update >/dev/null ||
    die "OpenRC is required."
[ -t 0 ] && [ -t 1 ] || die "Download this script, then run it in an interactive terminal."
case "$(uname -m)" in
    x86_64) arch=64 ;;
    aarch64) arch=arm64-v8a ;;
    *) die "Only x86_64 and aarch64 are supported." ;;
esac

for path in "$BIN" "$CONF" "$SERVICE" "$CLIENT" /etc/runlevels/default/xray; do
    if [ -e "$path" ] || [ -L "$path" ]; then
        die "Existing path: $path. This installer will not overwrite it."
    fi
done
if command -v xray >/dev/null 2>&1 || id xray >/dev/null 2>&1 ||
   grep -q '^xray:' /etc/group; then
    die "Existing Xray binary or service account; inspect manually before installing."
fi

# Accept only DNS names / IPv4-style host strings, not URLs or IPv6 literals.
valid_host() {
    printf '%s\n' "$1" | grep -Eq '^[A-Za-z0-9]([A-Za-z0-9.-]*[A-Za-z0-9])?$' &&
        [ "${#1}" -le 253 ] && ! printf '%s\n' "$1" | grep -q '\.\.'
}
normalize_port() {
    case "$1" in ''|*[!0-9]*) return 1 ;; esac
    [ "${#1}" -le 5 ] || return 1
    awk -v p="$1" 'BEGIN { if (p < 1 || p > 65535) exit 1; printf "%d", p }'
}
printf '\nNAT VPS Init / Alpine %s / %s\n\n' "$(cat /etc/alpine-release)" "$(uname -m)"
printf 'Public IPv4 address or DNS hostname: '
read -r host
valid_host "$host" || die "Invalid public address."
printf 'External TCP port assigned by provider: '
read -r input
public_port=$(normalize_port "$input") || die "Invalid external port."
printf 'Internal TCP listen port [20876]: '
read -r input
local_port=$(normalize_port "${input:-20876}") || die "Invalid local port."
[ "$local_port" -ge 1024 ] || die "Use an unprivileged internal port (1024-65535)."
if netstat -lnt | awk -v p="$local_port" '$1 ~ /^tcp/ && $4 ~ (":" p "$") {found=1} END {exit !found}'; then
    die "Internal TCP port $local_port is already listening."
fi
printf 'REALITY SNI hostname [www.softbank.jp]: '
read -r input
sni=${input:-www.softbank.jp}
valid_host "$sni" || die "Invalid SNI."
case "$sni" in *.*) ;; *) die "SNI must be a qualified hostname." ;; esac
printf 'Xray release tag [latest stable, or e.g. v26.11.9]: '
read -r input
tag=${input:-latest}
case "$tag" in
    latest) base=https://github.com/XTLS/Xray-core/releases/latest/download ;;
    *) printf '%s\n' "$tag" | grep -Eq '^v[0-9]+\.[0-9]+\.[0-9]+$' ||
           die "Invalid release tag."
       base=https://github.com/XTLS/Xray-core/releases/download/$tag ;;
esac
printf '\nPublic endpoint: %s:%s\nInternal listener: 0.0.0.0:%s\nTLS target: %s:443\nRelease: %s\n' \
    "$host" "$public_port" "$local_port" "$sni" "$tag"
printf 'Confirm fresh installation? [y/N]: '
read -r answer
case "$answer" in y|Y|yes|YES) ;; *) echo 'Cancelled.'; exit 0 ;; esac

mkdir "$LOCK" || die "Another installation is running (or stale lock: $LOCK)."
tmp=''
committed=0
group_created=0
user_created=0
conf_created=0
bin_created=0
service_created=0
client_created=0
cleanup() {
    result=$?
    trap - EXIT HUP INT TERM
    set +e
    if [ "$committed" = 0 ]; then
        if [ "$service_created" = 1 ]; then
            rc-service xray stop >/dev/null 2>&1
            rc-update del xray default >/dev/null 2>&1
            rm -f "$SERVICE"
        fi
        [ "$client_created" = 0 ] || rm -f "$CLIENT"
        [ "$conf_created" = 0 ] || { rm -f "$CONF/config.json"; rmdir "$CONF"; }
        [ "$bin_created" = 0 ] || rm -f "$BIN"
        [ "$user_created" = 0 ] || deluser xray
        [ "$group_created" = 0 ] || delgroup xray
        printf 'Installation not completed; attempted rollback of newly created Xray resources. APK dependencies are retained.\n' >&2
    fi
    [ -z "$tmp" ] || rm -rf "$tmp"
    rmdir "$LOCK"
    exit "$result"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
trap 'exit 129' HUP
# Check again after taking the lock.
for path in "$BIN" "$CONF" "$SERVICE" "$CLIENT" /etc/runlevels/default/xray; do
    [ ! -e "$path" ] && [ ! -L "$path" ] || die "Existing path: $path"
done

apk add --no-cache curl ca-certificates openssl unzip
tmp=$(mktemp -d)
printf '\nChecking TLS 1.3, certificate and HTTP/2...\n'
timeout 20 openssl s_client -connect "$sni:443" -servername "$sni" \
    -verify_hostname "$sni" -verify_return_error -tls1_3 -alpn h2 \
    </dev/null >"$tmp/tls" 2>&1 || die "TLS target handshake failed."
grep -q 'ALPN protocol: h2' "$tmp/tls" || die "Target did not negotiate HTTP/2."
grep -q 'Verify return code: 0 (ok)' "$tmp/tls" || die "Target certificate verification failed."

url="$base/Xray-linux-$arch.zip"
curl -fL --retry 2 --connect-timeout 15 --max-time 180 "$url" -o "$tmp/xray.zip"
curl -fL --retry 2 --connect-timeout 15 --max-time 60 "$url.dgst" -o "$tmp/xray.zip.dgst"
expected=$(awk -F '= ' '/256=/ {print $2}' "$tmp/xray.zip.dgst" | tr -d '\r' | tr 'A-F' 'a-f')
actual=$(sha256sum "$tmp/xray.zip" | awk '{print $1}')
[ "$expected" = "$actual" ] || die "SHA256 mismatch or missing digest."
unzip -q "$tmp/xray.zip" xray -d "$tmp"
chmod 755 "$tmp/xray"
"$tmp/xray" version

uuid=$("$tmp/xray" uuid)
keys=$("$tmp/xray" x25519)
private=$(printf '%s\n' "$keys" | awk -F ': *' 'tolower($1) ~ /^private/ {print $2; exit}')
password=$(printf '%s\n' "$keys" | awk -F ': *' 'tolower($1) ~ /^(password|public)/ {print $2; exit}')
sid=$(openssl rand -hex 8)
printf '%s\n' "$uuid" | grep -Eq '^[0-9a-fA-F-]{36}$' || die "Invalid generated UUID."
for key in "$private" "$password"; do
    printf '%s\n' "$key" | grep -Eq '^[A-Za-z0-9_-]{43}$' || die "Unexpected x25519 output."
done

cat > "$tmp/config.json" <<EOF
{
  "log": {"loglevel": "warning"},
  "inbounds": [{
    "listen": "0.0.0.0",
    "port": $local_port,
    "protocol": "vless",
    "settings": {
      "clients": [{"id": "$uuid", "flow": "xtls-rprx-vision"}],
      "decryption": "none"
    },
    "streamSettings": {
      "network": "raw",
      "security": "reality",
      "realitySettings": {
        "show": false,
        "target": "$sni:443",
        "xver": 0,
        "serverNames": ["$sni"],
        "privateKey": "$private",
        "shortIds": ["$sid"]
      }
    }
  }],
  "outbounds": [{"protocol": "freedom", "tag": "direct"}]
}
EOF
"$tmp/xray" run -test -config "$tmp/config.json"

addgroup -S xray
group_created=1
adduser -S -D -H -s /sbin/nologin -G xray xray
user_created=1
mkdir "$CONF"
conf_created=1
chown root:xray "$CONF"
chmod 750 "$CONF"
install -m 640 -o root -g xray "$tmp/config.json" "$CONF/config.json"
mkdir -p /usr/local/bin
bin_created=1
install -m 755 "$tmp/xray" "$BIN"

service_created=1
cat > "$SERVICE" <<'EOF'
#!/sbin/openrc-run
name="Xray"
description="Xray VLESS REALITY proxy"
command="/usr/local/bin/xray"
command_args="run -config /etc/xray/config.json"
command_user="xray:xray"
supervisor="supervise-daemon"
respawn_delay=5
respawn_max=5
respawn_period=60
depend() {
    need net
    after firewall
}
start_pre() {
    "$command" run -test -config /etc/xray/config.json
}
EOF
chmod 755 "$SERVICE"
rc-service xray start
sleep 2
rc-service xray status
netstat -lnt | awk -v p="$local_port" '$1 ~ /^tcp/ && $4 ~ (":" p "$") {found=1} END {exit !found}' ||
    die "Expected internal TCP listener not found."
rc-update add xray default

client_created=1
printf 'vless://%s@%s:%s?encryption=none&security=reality&sni=%s&fp=chrome&pbk=%s&sid=%s&type=tcp&flow=xtls-rprx-vision#NAT-REALITY\n' \
    "$uuid" "$host" "$public_port" "$sni" "$password" "$sid" > "$CLIENT"
chmod 600 "$CLIENT"
committed=1

printf '\nLocal deployment successful. Configure provider TCP mapping %s -> %s.\n' "$public_port" "$local_port"
printf 'Client link saved to %s (root only). Public connectivity is not yet verified.\n' "$CLIENT"
printf 'Display private import URL now? [y/N]: '
if read -r answer; then
    case "$answer" in y|Y|yes|YES) cat "$CLIENT" ;; esac
fi
exit 0
