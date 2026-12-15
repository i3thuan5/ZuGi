# docker-gen 產生 ê 設定。
# 正式機 ê _location 也愛有 vhost 才會 include，nginx -t 才會檢查著。
. "$(dirname "$0")/../lib.sh"

for f in nginx/vhost.d/*_location; do
  create_app_backend -e VIRTUAL_HOST="$(basename "$f" _location)"
done
sleep 5

conf=$(docker compose exec -T nginx-proxy cat /etc/nginx/conf.d/default.conf)
assert_equal "# nginx-proxy" "$(head -1 <<< "$conf" | cut -c1-13)" "default.conf 應該是 docker-gen 產生--ê，毋過毋是"
docker compose exec -T nginx-proxy nginx -t
assert_equal 0 $? "nginx -t"
for f in nginx/vhost.d/*_location; do
  grep -qF "include /etc/nginx/vhost.d/${f##*/};" <<< "$conf"
  assert_equal 0 $? "應該成功 include ${f##*/}，毋過無"
done

remove_app_backends
exit $fail
