#!/usr/bin/env sh
# 자료 DB · 정합성 확인에서 함께 볼 회사 자료 PDF를 site/docs/ 로 복사합니다(git 제외).
# 원본: 정합성 확인 앱이 이미 올려 둔 PDF(ff/verify-app/public/docs, 파일 이름은 해시) + 이름 목록 index.json.
# PDF만 복사합니다(이력서 등 텍스트 원문은 복사하지 않음).  다른 위치면 VERIFY_DOCS=경로
set -eu
SRC="${VERIFY_DOCS:-../ff/verify-app/public/docs}"
DST=site/docs
if [ ! -f "$SRC/index.json" ]; then
  echo "⚠ PDF 원본 목록이 없습니다: $SRC/index.json — PDF 보기 없이 진행" >&2
  exit 0
fi
rm -rf "$DST" && mkdir -p "$DST"
python3 - "$SRC" "$DST" <<'PY'
import json, shutil, sys
from pathlib import Path
src, dst = Path(sys.argv[1]), Path(sys.argv[2])
idx = json.loads((src / "index.json").read_text(encoding="utf-8"))
out = {}
for name, d in idx.items():
    f = Path(d.get("file", "")).name
    if d.get("kind") == "pdf" and f.endswith(".pdf") and (src / f).is_file():
        shutil.copy2(src / f, dst / f)
        out[name] = {"file": "/docs/" + f, "kind": "pdf"}
(dst / "index.json").write_text(json.dumps(out, ensure_ascii=False, indent=1), encoding="utf-8")
print(f"PDF {len(out)}건 → {dst}")
PY
