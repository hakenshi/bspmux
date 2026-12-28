#!/bin/sh
set -eu

REPO="hakenshi/bspmux"
INSTALL_DIR="${INSTALL_DIR:-$HOME/.local/bin}"
VERSION="${BSPMUX_VERSION:-latest}"

os=$(uname -s)
arch=$(uname -m)

case "$os" in
  Linux) os_slug="linux" ;;
  *)
    echo "bspmux installer: unsupported OS '$os' (currently Linux x86_64)" >&2
    exit 1
    ;;
esac

case "$arch" in
  x86_64|amd64) arch_slug="x86_64" ;;
  *)
    echo "bspmux installer: unsupported architecture '$arch' (currently x86_64)" >&2
    exit 1
    ;;
esac

if [ "$VERSION" = "latest" ]; then
  base_url="https://github.com/$REPO/releases/latest/download"
else
  base_url="https://github.com/$REPO/releases/download/$VERSION"
fi

tmp=$(mktemp -d "${TMPDIR:-/tmp}/bspmux-install.XXXXXX")
trap 'rm -rf "$tmp"' EXIT

archive="bspmux-${os_slug}-${arch_slug}.tar.gz"
sums="SHA256SUMS.txt"

echo "Downloading $archive from $base_url ..."
curl -fsSL "$base_url/$archive" -o "$tmp/$archive"
curl -fsSL "$base_url/$sums" -o "$tmp/$sums"

if command -v sha256sum >/dev/null 2>&1; then
  (
    cd "$tmp"
    grep "  $archive\$" "$sums" > "$tmp/check.sha256"
    sha256sum -c "$tmp/check.sha256"
  )
elif command -v shasum >/dev/null 2>&1; then
  (
    cd "$tmp"
    grep "  $archive\$" "$sums" > "$tmp/check.sha256"
    shasum -a 256 -c "$tmp/check.sha256"
  )
else
  echo "warning: sha256sum/shasum not found; skipping checksum verification" >&2
fi

mkdir -p "$INSTALL_DIR"
tar -xzf "$tmp/$archive" -C "$tmp"
install -m 755 "$tmp/bspmux" "$INSTALL_DIR/bspmux"

echo "Installed: $INSTALL_DIR/bspmux"
"$INSTALL_DIR/bspmux" --version || true

case ":$PATH:" in
  *":$INSTALL_DIR:"*) ;;
  *)
    echo ""
    echo "Note: $INSTALL_DIR is not in your PATH. Add this to your shell config:"
    echo "  export PATH=\"$INSTALL_DIR:\$PATH\""
    ;;
esac
