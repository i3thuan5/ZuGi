# ci/test-docker.sh 佮 ci/tests/*.sh 開頭 source 這个檔。
# 無用 set -e：檢查失敗也繼續走，上尾 ê 清理一定會走著。
set -uo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
echo "== $(basename "$0" .sh)"

fail=0
assert_equal() {  # assert_equal <預期> <實際> <說明>，參數順序綴 Python ê assertEqual
  local expected=$1 actual=$2 message=$3
  if [[ $actual == "$expected" ]]; then
    echo "ok   $message"
  else
    echo "FAIL $message：預期 '$expected'，得著 '$actual'"
    fail=1
  fi
}

# Travis 共 curl 重新定義做會 retry ê shell 函式，毋過干焦佇伊家己 ê shell。
# 測試檔是另外 ê bash process，遮 ê curl 是 curl 本身。
connect() {
  local host=$1
  curl -s -o /dev/null -w '%{http_code}' -H "Host: $host" http://localhost/
}
upload_2MB() {  # POST 2MB
  local host=$1
  head -c 2097152 /dev/zero |
    curl -s -o /dev/null -w '%{http_code}' -H "Host: $host" --data-binary @- http://localhost/
}

# 測試後端攏有 label zugi-ci-test。測試檔一个一个走，remove_app_backends 刣著 ê 就是這馬這个檔 ê。
BASE=$(sed -n 's/^FROM //p' nginx/Dockerfile)
# 後端收啥物 body 攏回 200：家己袂回 413、405，測試得著 ê 狀態碼一定是代理回 ê。
create_app_backend() {  # create_app_backend -e VIRTUAL_HOST=... [其他 docker run 參數]
  docker run -d --rm --label zugi-ci-test --network nginx-bridge "$@" "$BASE" sh -c "
    echo 'server { listen 80; client_max_body_size 0; location / { return 200; } }' \
      > /etc/nginx/conf.d/default.conf
    exec nginx -g 'daemon off;'" >/dev/null
}
remove_app_backends() {
  docker ps -aq --filter label=zugi-ci-test | xargs -r docker rm -f >/dev/null
}
