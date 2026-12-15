#!/usr/bin/env bash
# 用法：bash ci/test-docker.sh（愛有 docker，會用著 80 port）
# 毋通佇正式機走：結束 ê 時會 docker compose down。
#
# 測試檔是普通 ê script，一个一个走，毋管一个失敗無，攏繼續走，上尾才用 exit 決定結果。
# compose 起來了後，嘛會當單獨走一个，親像 bash ci/tests/routing.sh。
. "$(dirname "$0")/lib.sh"

# 先清頂一擺中斷留落來 ê 測試後端
remove_app_backends
docker compose up -d --build || exit 1

bash ci/tests/routing.sh || fail=1
bash ci/tests/maintenance.sh || fail=1
bash ci/tests/generated-conf.sh || fail=1
bash ci/tests/body-size.sh || fail=1

# log 愛佇 down 進前印；測試後端接佇 nginx-bridge，愛先清，compose down tsiah 刣會掉這个網路
[[ $fail == 0 ]] || docker compose logs
remove_app_backends
docker compose down

exit $fail
