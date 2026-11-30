#!/usr/bin/env sh
# 자료 DB의 'LLM Wiki 구조도' 팝업이 보여 줄 구조도 HTML을 site/wiki/structure.html 로 복사합니다(git 제외).
# 원본: ff/llm-wiki/scripts/build_html.py --public 이 만든 공개본(대외비 문서 원문 제외)
#       → ff/verify-app/public/wiki/index.html.  다른 위치면 WIKI_MAP=파일경로
# 위키를 고친 뒤에는 먼저  python ../ff/llm-wiki/scripts/build_html.py --public  으로 공개본을 다시 만듭니다.
set -eu
SRC="${WIKI_MAP:-../ff/verify-app/public/wiki/index.html}"
if [ ! -f "$SRC" ]; then
  echo "⚠ 위키 구조도 공개본이 없습니다: $SRC — 구조도 팝업 없이 진행" >&2
  exit 0
fi
mkdir -p site/wiki
cp "$SRC" site/wiki/structure.html
echo "위키 구조도 → site/wiki/structure.html"
