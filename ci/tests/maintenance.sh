# 後端連袂著回 502，移除容器了後回 503。兩種攏愛有維護頁面。
. "$(dirname "$0")/../lib.sh"

create_app_backend -e VIRTUAL_HOST=ok.ci.test
create_app_backend -e VIRTUAL_HOST=down.ci.test -e VIRTUAL_PORT=81
sleep 5

assert_equal 200 "$(connect ok.ci.test)" 'ok.ci.test GET'
assert_equal 502 "$(connect down.ci.test)" "down.ci.test"
response=$(curl -si -H 'Host: down.ci.test' http://localhost/)
grep -qF '網站維護中 (502)' <<< "$response"
assert_equal 0 $? 'down.ci.test 顯示 502 維護頁'
grep -qiE '^Retry-After: 600[[:space:]]*$' <<< "$response"
assert_equal 0 $? '502 Retry-After'

# acme-companion 寫入舊路徑，nginx 愛讀著仝一个 volume ê 檔案。
challenge="/.well-known/acme-challenge/zugi-ci-$$"
docker compose exec -T nginx-proxy-acme sh -ec '
  mkdir -p /usr/share/nginx/html/.well-known/acme-challenge
  printf "zugi-ci-acme" > "/usr/share/nginx/html$1"
' sh "$challenge"
assert_equal 0 $? '準備 ACME challenge'
assert_equal 'zugi-ci-acme' "$(curl -fsS -H 'Host: ok.ci.test' "http://localhost$challenge")" \
  'nginx 讀著 ACME challenge'
docker compose exec -T nginx-proxy-acme rm -f "/usr/share/nginx/html$challenge"

remove_app_backends

# 等 docker-gen 重寫設定、nginx reload。
for ((i = 0; i < 10; i++)); do
  status=$(curl -s --max-time 2 -o /dev/null -w '%{http_code}' \
    -H 'Host: down.ci.test' http://localhost/)
  [[ $status == 503 ]] && break
  sleep 1
done
assert_equal 503 "$status" 'down.ci.test 停止後回 503'
response=$(curl -si -H 'Host: down.ci.test' http://localhost/)
grep -qF '網站維護中 (503)' <<< "$response"
assert_equal 0 $? 'down.ci.test 顯示 503 維護頁'
assert_equal 404 "$(curl -s -o /dev/null -w '%{http_code}' \
  -H 'Host: down.ci.test' http://localhost/50x.html)" '50x.html 是內部頁面'

exit $fail
