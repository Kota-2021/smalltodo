#!/bin/bash
set -e

echo "=== Goビルド開始 ==="

echo "--- resolver ---"
cd /src/resolver
go mod tidy
GOARCH=arm64 GOOS=linux go build -o /dist/resolver/bootstrap .
echo "--- resolver 完了 ---"

echo "--- post-confirmation ---"
cd /src/post-confirmation
go mod tidy
GOARCH=arm64 GOOS=linux go build -o /dist/post-confirmation/bootstrap .
echo "--- post-confirmation 完了 ---"

echo "=== ビルド完了 ==="
