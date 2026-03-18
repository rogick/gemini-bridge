#!/usr/bin/env bash
set -e

APP="gemini-bridge"
DIST="./dist"
VERSION=$(git describe --tags --always --dirty 2>/dev/null || echo "dev")

echo "==> Versão: $VERSION"
echo "==> Limpando dist..."
rm -rf "$DIST"
mkdir -p "$DIST"

echo "==> Baixando dependências..."
go mod download

build() {
  local GOOS=$1
  local GOARCH=$2
  local EXT=$3
  local OUT="$DIST/${APP}-${VERSION}-${GOOS}-${GOARCH}${EXT}"
  echo "    Compilando $OUT..."
  GOOS=$GOOS GOARCH=$GOARCH go build -ldflags="-s -w -X main.version=${VERSION}" -o "$OUT" .
}

echo "==> Compilando para todas as plataformas..."
build windows amd64 .exe
build linux   amd64 ""
build linux   arm64 ""
build darwin  amd64 ""
build darwin  arm64 ""

echo "==> Gerando SHA256SUMS..."
(cd "$DIST" && sha256sum * > SHA256SUMS && cat SHA256SUMS)

echo ""
echo "==> Binários gerados em $DIST/:"
ls -lh "$DIST"
