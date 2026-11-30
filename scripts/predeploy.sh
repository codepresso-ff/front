#!/usr/bin/env sh
# 배포·로컬 미리보기 전에 저장소 밖 공유 파일을 site/ 아래로 복사합니다(복사본은 git에 넣지 않음).
# scripts/shared/*.sh 를 이름 순서대로 실행합니다. 기능을 빼려면 그 스크립트만 지우면 됩니다.
#   firebase.json predeploy 가 자동으로 부르고, 로컬에서는:  sh scripts/predeploy.sh
set -eu
cd "$(dirname "$0")/.."
for s in scripts/shared/*.sh; do
  [ -e "$s" ] || continue
  sh "$s"
done
