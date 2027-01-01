#!/bin/sh
# Builds the web app on Vercel, which has no Flutter of its own.
set -e
VERSION=3.50.3
[ -d .flutter ] || git clone --quiet --depth 1 --branch "$VERSION" https://github.com/flutter/flutter.git .flutter
export PATH="$PWD/.flutter/bin:$PATH"
flutter --version
if [ "$ARA_SAMPLE_DATA" = "1" ]; then
  flutter build web --release
else
  flutter build web --release --dart-define-from-file=config/app.json
fi
