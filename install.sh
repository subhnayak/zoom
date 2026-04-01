#!/usr/bin/env bash

echo "📦 Installing zoom..."

mkdir -p ~/.local/bin
cp zoom.sh ~/.local/bin/zoom
chmod +x ~/.local/bin/zoom

echo "✅ Installed to ~/.local/bin/zoom"

echo "👉 Add this to your PATH if not already:"
echo 'export PATH="$HOME/.local/bin:$PATH"'