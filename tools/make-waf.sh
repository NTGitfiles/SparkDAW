#!/usr/bin/env bash
# Generate the waf 2.0.26 entry script expected by Ardour's wscript.
# All inputs/outputs stay inside SparkDAW.
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
CACHE="$ROOT/tools/cache"
SRC="$ROOT/src"
WAF_TAR="$CACHE/waf-2.0.26.tar.bz2"
WAF_DIR="$CACHE/waf-2.0.26"
WAF_OUT="$SRC/waf"

if [ -x "$WAF_OUT" ] && "$WAF_OUT" --version >/dev/null 2>&1; then
  echo "==> waf already present: $($WAF_OUT --version)"
  exit 0
fi

if [ ! -d "$WAF_DIR" ]; then
  echo "==> extracting $WAF_TAR"
  tar -xjf "$WAF_TAR" -C "$CACHE"
fi

cd "$WAF_DIR"

# tools/patches/waf-str.patch makes Python 3 paths work in waflib/Task.py.
if patch -R --dry-run -p1 < "$SRC/tools/patches/waf-str.patch" >/dev/null 2>&1; then
  echo "==> waf-str.patch already applied"
else
  echo "==> applying waf-str.patch"
  patch -p1 < "$SRC/tools/patches/waf-str.patch"
fi

# waf-light embeds extra tools by NAME from waflib/extras, not by path.
cp "$SRC/tools/autowaf.py" "$WAF_DIR/waflib/extras/autowaf.py"
cp "$SRC/tools/misc.py"     "$WAF_DIR/waflib/extras/misc.py"

echo "==> building self-contained waf"
./waf-light -v --make-waf \
  --tools="doxygen,clang_compilation_database,autowaf,misc" \
  --prelude=''

cp ./waf "$WAF_OUT"
chmod +x "$WAF_OUT"
"$WAF_OUT" --version
echo "==> wrote $WAF_OUT"
