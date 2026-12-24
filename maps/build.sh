#!/usr/bin/env bash
# Dựng toàn bộ gói bản đồ Stampa vào maps/dist. Cần: pmtiles, node, python3.
# Dùng: maps/build.sh [bản Protomaps, VD 20261223] [URL gốc]
set -euo pipefail
cd "$(dirname "$0")"
V=${1:-20261223}; BASE=${2:-https://stampa-maps.nhutnm.id.vn}
SRC=https://build.protomaps.com/$V.pmtiles
mkdir -p work/npm
[ -d work/npm/node_modules/@protomaps ] || (cd work/npm && npm init -y >/dev/null && npm i --ignore-scripts @protomaps/basemaps@5.7.2 @maplibre/maplibre-gl-style-spec)
[ -x work/venv/bin/python ] || { python3 -m venv work/venv; work/venv/bin/pip -q install pmtiles; }
[ -d work/assets/fonts ] || { mkdir -p work/assets; curl -fsSL https://github.com/protomaps/basemaps-assets/archive/refs/heads/main.tar.gz | tar xz --strip-components=1 -C work/assets; }
[ -f "work/world-$V.pmtiles" ] || pmtiles extract "$SRC" "work/world-$V.pmtiles" --maxzoom=6
[ -f "work/vn-$V.pmtiles" ] || pmtiles extract "$SRC" "work/vn-$V.pmtiles" --region=coverage.geojson --minzoom=7 --maxzoom=14

rm -rf dist; mkdir -p "dist/tiles/$V" dist/fonts/v1 dist/sprites/v1
# Hai tệp chạy song song; còn sót nhãn ở hai quần đảo thì dừng ở đây.
pids=()
for n in world vn; do
  { work/venv/bin/python clean.py "work/$n-$V.pmtiles" "dist/tiles/$V/$n.pmtiles" && work/venv/bin/python scan.py "dist/tiles/$V/$n.pmtiles"; } & pids+=($!)
done
for p in "${pids[@]}"; do wait "$p"; done
for f in Regular Medium Italic; do cp -R "work/assets/fonts/Noto Sans $f" dist/fonts/v1/; done
cp work/assets/fonts/OFL.txt dist/fonts/v1/
for n in light dark; do cp work/assets/sprites/v4/$n{,@2x}.{json,png} dist/sprites/v1/; done
node style.mjs "$BASE" dist "$V"
(cd dist && find . -type f ! -name SHA256SUMS -print0 | sort -z | xargs -0 shasum -a 256 > SHA256SUMS)
du -sh dist
