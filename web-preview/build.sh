#!/usr/bin/env bash
# Build bản web xem thử vào web-preview/dist. Chạy được trên Vercel (tự tải Flutter) và trên máy (dùng Flutter có sẵn).
set -euo pipefail
cd "$(dirname "$0")"
FLUTTER_VERSION=3.50.1

if ! command -v flutter >/dev/null; then
  for t in git unzip xz find; do command -v "$t" >/dev/null || dnf install -y git unzip xz tar gzip which findutils; done
  [ -d .cache/flutter ] || git clone --quiet --depth 1 --branch "$FLUTTER_VERSION" https://github.com/flutter/flutter.git .cache/flutter
  export PATH="$PWD/.cache/flutter/bin:$PATH"
  git config --global --add safe.directory "$PWD/.cache/flutter"
fi
flutter --version

# Không truyền APP_ID / APP_SECRET vào bản web: api/proxy.mjs ký thay.
(cd ../app && flutter pub get && flutter build web --release --base-href /app/ --dart-define=STAMPA_WEB_PROXY=true)

rm -rf dist && mkdir dist
cp -R public/. dist/
cp -R ../app/build/web dist/app
cp ../app/assets/fonts/BeVietnamPro-{Regular,SemiBold,ExtraBold}.ttf dist/
cp ../app/assets/branding/icon.svg dist/icon.svg
# Nhật ký API cho khung giả lập: phải nạp trước Flutter.
sed 's#<script src="splash/splash.js"></script>#<script src="/tap.js"></script>&#' ../app/build/web/index.html > dist/app/index.html
grep -q '/tap.js' dist/app/index.html

# Chốt chặn: secret không được lọt vào thư mục public.
if [ -n "${STAMPA_APP_SECRET:-}" ] && grep -rqF -- "$STAMPA_APP_SECRET" dist; then
  echo 'LỖI: STAMPA_APP_SECRET có trong bản build' >&2; exit 1
fi
echo "Xong: web-preview/dist"
