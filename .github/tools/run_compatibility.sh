#!/bin/bash
# Run one validated matrix row in a disposable environment.
set -euo pipefail
umask 077
: "$TEST" "$SCRIPT" "$OS" "$VERSION" "$ARCH" "$PROVIDER" "$SECONDS_LIMIT"
case "$ARCH" in amd64) expected_arch=x86_64;; arm64) expected_arch=aarch64;; *) exit 2;; esac
test "$(uname -m)" = "$expected_arch"
case "$TEST" in scripts/*/tests/*.sh) ;; *) exit 2;; esac
test -f "$TEST"
echo "Test: $SCRIPT | $OS $VERSION | $ARCH | $PROVIDER | commit $(git rev-parse HEAD)"
case "$PROVIDER" in
  docker)
    case "$IMAGE" in alpine:*|ubuntu:*|debian:*) ;; *) exit 2;; esac
    timeout "$SECONDS_LIMIT" docker run --rm --pull always --mount "type=bind,src=$PWD,dst=/repo,readonly" -w /repo \
      -e "EXPECTED_OS=$OS" -e "EXPECTED_VERSION=$VERSION" -e "EXPECTED_ARCH=$expected_arch" \
      "$IMAGE" sh -eu -c 'cat /etc/os-release; uname -m; . /etc/os-release; test "$ID" = "$EXPECTED_OS"; case "$VERSION_ID" in "$EXPECTED_VERSION"|"$EXPECTED_VERSION".*) ;; *) exit 1;; esac; test "$(uname -m)" = "$EXPECTED_ARCH"; exec sh "$1"' sh "$TEST"
    ;;
  github-hosted)
    expected_os=$OS
    expected_version=$VERSION
    (
      . /etc/os-release
      test "$ID" = "$expected_os" && test "$VERSION_ID" = "$expected_version"
    )
    cat /etc/os-release
    timeout "$SECONDS_LIMIT" env -i PATH="$PATH" HOME="$HOME" CI=true sh "$TEST"
    ;;
  qemu)
    test "$OS" = alpine
    case "$VERSION" in 3.22.6|3.23.6) ;; *) exit 2;; esac
    tmp=$(mktemp -d)
    trap 'rm -rf -- "$tmp"' EXIT
    sudo apt-get update -qq
    case "$ARCH" in
      amd64) firmware=bios; serial=ttyS0; sudo apt-get install -y qemu-system-x86 cloud-image-utils ;;
      arm64) firmware=uefi; serial=ttyAMA0; sudo apt-get install -y qemu-system-arm qemu-efi-aarch64 cloud-image-utils ;;
    esac
    base="https://dl-cdn.alpinelinux.org/alpine/v${VERSION%.*}/releases/cloud"
    file="alpine-$VERSION-$expected_arch-$firmware-cloudinit-r0.qcow2"
    curl -fSL --retry 2 --max-time 300 "$base/$file" -o "$tmp/disk.qcow2"
    curl -fSL --retry 2 --max-time 60 "$base/$file.sha512" -o "$tmp/digest"
    digest=$(awk 'NR==1 {print $1}' "$tmp/digest")
    [[ "$digest" =~ ^[0-9a-fA-F]{128}$ ]]
    printf '%s  %s\n' "$digest" "$tmp/disk.qcow2" | sha512sum -c -
    git archive --format=tar.gz HEAD > "$tmp/repo.tar.gz"
    python3 - "$tmp" "$TEST" "$VERSION" "$expected_arch" "$serial" "$SECONDS_LIMIT" <<'PY'
import base64
import json
import shlex
import sys
from pathlib import Path

root, test, version, arch, serial, limit = sys.argv[1:]
root = Path(root)
guest = """#!/bin/sh
set -eu
exec > /dev/%s 2>&1
echo SCRIPTSBOX_GUEST_STARTED
mkdir /repo
tar -xzf /root/scriptsbox.tar.gz -C /repo
cd /repo
test "$(cat /etc/alpine-release)" = %s
test "$(uname -m)" = %s
echo "SCRIPTSBOX_OS=$(cat /etc/alpine-release)"
echo "SCRIPTSBOX_ARCH=$(uname -m)"
if timeout %s sh %s; then
    echo SCRIPTSBOX_TEST_RESULT=PASS
else
    echo SCRIPTSBOX_TEST_RESULT=FAIL
fi
poweroff
""" % (serial, shlex.quote(version), shlex.quote(arch), limit, shlex.quote(test))
data = {"write_files": [
    {"path": "/root/scriptsbox.tar.gz", "encoding": "b64", "permissions": "0600",
     "content": base64.b64encode((root / "repo.tar.gz").read_bytes()).decode()},
    {"path": "/root/run-test.sh", "permissions": "0700", "content": guest}],
    "runcmd": [["/bin/sh", "/root/run-test.sh"]]}
(root / "user-data").write_text("#cloud-config\n" + json.dumps(data))
(root / "meta-data").write_text("instance-id: scriptsbox-ci\nlocal-hostname: scriptsbox-ci\n")
PY
    cloud-localds "$tmp/seed.img" "$tmp/user-data" "$tmp/meta-data"
    qemu-img resize "$tmp/disk.qcow2" 8G
    if [ "$ARCH" = amd64 ]; then
      timeout "$((SECONDS_LIMIT + 420))" qemu-system-x86_64 -machine q35,accel=tcg -cpu max -smp 2 -m 2048 \
        -display none -monitor none -serial stdio -no-reboot \
        -drive "file=$tmp/disk.qcow2,format=qcow2,if=virtio" -drive "file=$tmp/seed.img,format=raw,if=virtio,readonly=on" \
        -nic user,model=virtio-net-pci > "$tmp/serial.log" 2>&1
    else
      timeout "$((SECONDS_LIMIT + 420))" qemu-system-aarch64 -machine virt,accel=tcg -cpu cortex-a72 -smp 2 -m 2048 \
        -bios /usr/share/AAVMF/AAVMF_CODE.fd -display none -monitor none -serial stdio -no-reboot \
        -drive "file=$tmp/disk.qcow2,format=qcow2,if=virtio" -drive "file=$tmp/seed.img,format=raw,if=virtio,readonly=on" \
        -nic user,model=virtio-net-pci > "$tmp/serial.log" 2>&1
    fi
    tr -d '\r' < "$tmp/serial.log" > "$tmp/result.log"
    grep -E '^SCRIPTSBOX_[A-Z_]+=[A-Za-z0-9_.:/ -]+$|^SCRIPTSBOX_GUEST_STARTED$' "$tmp/result.log" || true
    test "$(grep -xc 'SCRIPTSBOX_TEST_RESULT=PASS' "$tmp/result.log")" = 1
    ! grep -qx 'SCRIPTSBOX_TEST_RESULT=FAIL' "$tmp/result.log"
    ;;
  *) echo "Unsupported provider" >&2; exit 2 ;;
esac
echo "E2E PASS"
