#!/bin/sh
set -eu
umask 077
case "$(uname -s)/$(uname -m)" in
  Linux/x86_64) file=nucleus-linux-amd64 ;;
  Darwin/arm64) file=nucleus-darwin-arm64 ;;
  *) echo "Nucleus requires Linux x86_64 or macOS arm64" >&2; exit 1 ;;
esac
for tool in curl gh jq shasum; do
  command -v "$tool" >/dev/null || { echo "Install $tool first" >&2; exit 1; }
done
dir=$(mktemp -d "/tmp/nucleus.XXXXXXXX")
trap 'rm -rf "$dir"' EXIT
trap 'exit 1' INT TERM HUP
cd "$dir"
base=https://github.com/nucleus-os/cli/releases
fetch() {
  curl -q --proto '=https' --proto-redir '=https' -fsSL --max-time 180 --max-filesize "$3" -o "$2" "$1"
}
fetch "$base/latest/download/manifest.json" manifest.json 1048576
version=$(jq -er '.version | select(test("^v[0-9]+\\.[0-9]+\\.[0-9]+$"))' manifest.json)
revision=$(jq -er '.revision | select(test("^[0-9a-f]{40}$"))' manifest.json)
verify() {
  gh attestation verify "$1" --bundle provenance.json --repo nucleus-os/nucleus \
    --signer-workflow nucleus-os/nucleus/.github/workflows/cli-candidate.yml \
    --source-ref refs/heads/main --source-digest "$revision" --deny-self-hosted-runners
}
fetch "$base/download/$version/provenance.json" provenance.json 4194304
verify manifest.json
fetch "$base/download/$version/$file" "$file" 1073741824
verify "$file"
expected=$(jq -er --arg file "$file" '[.artifacts[] | select(.file == $file)] | select(length == 1) | .[0].sha256' manifest.json)
actual=$(shasum -a 256 "$file")
[ "${actual%% *}" = "$expected" ] || { echo "Nucleus executable checksum mismatch" >&2; exit 1; }
digest=$(shasum -a 256 manifest.json)
chmod 700 "$file"
"./$file" install --manifest "$PWD/manifest.json" --sha256 "${digest%% *}"
