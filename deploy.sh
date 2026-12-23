#!/usr/bin/env bash
set -euo pipefail

# 사용법: ./deploy.sh <버전> [업데이트 메모]
# 예시:   ./deploy.sh 1.0.1 "신규 보스 패턴 추가"
VER="${1:-}"
NOTE="${2:-기능 개선 및 버그 수정}"
TODAY="$(date +%Y-%m-%d)"

if [ -z "$VER" ]; then
  echo "사용법: ./deploy.sh <새 버전> [짧은 메모]"
  echo "예시:   ./deploy.sh 1.0.1 \"신규 스테이지 밸런스 조정\""
  exit 1
fi

python3 - "$VER" "$NOTE" "$TODAY" <<'PY'
import json, re, sys
from pathlib import Path

ver, note, today = sys.argv[1], sys.argv[2], sys.argv[3]

# 1. version.json 업데이트
Path("version.json").write_text(
    json.dumps({"version": ver, "updatedAt": today, "shortNote": note}, ensure_ascii=False, indent=2) + "\n",
    encoding="utf-8",
)

# 2. sw.js CACHE_NAME 업데이트
sw = Path("sw.js").read_text(encoding="utf-8")
sw = re.sub(r"const CACHE_NAME = 'sky-ace-1945-v[^']+';", f"const CACHE_NAME = 'sky-ace-1945-v{ver}';", sw, count=1)
Path("sw.js").write_text(sw, encoding="utf-8")

# 3. index.html APP_VERSION 및 기본 배지 텍스트 업데이트
html = Path("index.html").read_text(encoding="utf-8")
html = re.sub(r"const APP_VERSION='[^']+';", f"const APP_VERSION='{ver}';", html, count=1)
html = re.sub(r"📲 앱 · v[0-9.]+", f"📲 앱 · v{ver}", html)
html = re.sub(r"현재 버전 v[0-9.]+", f"현재 버전 v{ver}", html)
Path("index.html").write_text(html, encoding="utf-8")
print(f"Updated version.json, sw.js, index.html -> v{ver}")
PY

git add .nojekyll robots.txt manifest.json sw.js version.json index.html deploy.sh icons/
git commit -m "Release v${VER}: ${NOTE}"
git push origin main
echo "✅ 배포 푸시 완료! 약 30~60초 후 https://taming85.github.io/sky-ace-1945/ 에 반영되고, 설치된 앱에 자동 업데이트 알림이 뜹니다."
