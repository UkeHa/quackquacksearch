#!/usr/bin/env bash
# ==============================================================================
# Build a self-contained KDE Store / KRunner plugin archive (.tar.gz)
# Compatible with `krunner-plugininstaller install/uninstall %f`
# ==============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

RID="${1:-linux-x64}"
OUT_FILE="${2:-$REPO_ROOT/dist/quackquacksearch-krunner-${RID}.tar.gz}"
DOTNET_BIN="${DOTNET_BIN:-dotnet}"

STAGE_DIR="$(mktemp -d)"
trap 'rm -rf "$STAGE_DIR"' EXIT

echo "🦆 Building self-contained KDE Store KRunner archive for $RID..."
echo "   Using dotnet: $("$DOTNET_BIN" --version)"

mkdir -p "$STAGE_DIR/lib/cli" "$STAGE_DIR/lib/daemon" "$STAGE_DIR/lib/gui"

"$DOTNET_BIN" publish "$REPO_ROOT/src/QuackQuackSearch.Cli/QuackQuackSearch.Cli.csproj" \
    -c Release -r "$RID" --self-contained true -o "$STAGE_DIR/lib/cli" --nologo -v q

"$DOTNET_BIN" publish "$REPO_ROOT/src/QuackQuackSearch.Daemon/QuackQuackSearch.Daemon.csproj" \
    -c Release -r "$RID" --self-contained true -o "$STAGE_DIR/lib/daemon" --nologo -v q

"$DOTNET_BIN" publish "$REPO_ROOT/src/QuackQuackSearch.Gui/QuackQuackSearch.Gui.csproj" \
    -c Release -r "$RID" --self-contained true -o "$STAGE_DIR/lib/gui" --nologo -v q

cp "$REPO_ROOT/install.sh" "$REPO_ROOT/uninstall.sh" \
   "$REPO_ROOT/README.md" "$REPO_ROOT/README-DE.md" \
   "$REPO_ROOT/CHANGELOG.md" "$REPO_ROOT/LICENSE" \
   "$REPO_ROOT/qqs.png" "$STAGE_DIR/"
chmod +x "$STAGE_DIR/install.sh" "$STAGE_DIR/uninstall.sh"

mkdir -p "$(dirname "$OUT_FILE")"
tar -czf "$OUT_FILE" -C "$STAGE_DIR" .

echo "✅ Created: $OUT_FILE ($(du -h "$OUT_FILE" | cut -f1))"
