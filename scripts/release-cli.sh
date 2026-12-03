#!/usr/bin/env bash
# Install the signed Linux CLI into this job's private temp directory.
set -euo pipefail
case "$(uname -m)" in
    x86_64) arch=amd64 ;;
    aarch64) arch=arm64 ;;
    *) echo "No IronFlock CLI for $(uname -m)." >&2; exit 1 ;;
esac
dir=$(mktemp -d "$RUNNER_TEMP/ironflock.XXXXXX")
cd "$dir"
base=https://instance-registry.ironflock.com/dl/cli
fetch() { curl --fail --silent --show-error --location --retry 3 --proto '=https' --proto-redir '=https' "$base/$1" -o "$2"; }
fetch ironflock-bootstrap.asc key.asc
echo '930b953cdce504a31d726f88874e1f6ca5f0ab8f89872b9d806636dc8284c637  key.asc' | sha256sum --check
gpg --batch --dearmor --output bootstrap.gpg key.asc
signed() {
    fetch "$1" "$2"
    fetch "$1.asc" "$2.asc"
    gpgv --keyring "$dir/bootstrap.gpg" "$2.asc" "$2"
}
signed version.txt version.txt
version=$(tr -d '\r\n' < version.txt)
[[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]
signed "linux/$arch/$version/ironflock" ironflock
chmod 700 ironflock
help=$(./ironflock app publish --help)
if [[ $help != *--print-app-key* || $help != *--registry-login* || $help != *--image\ * ]]; then
    echo "Signed CLI $version lacks trusted app discovery or staged images." >&2
    exit 1
fi
echo "$dir" >> "$GITHUB_PATH"
