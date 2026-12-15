# 後端連袂著（VIRTUAL_PORT 指去無咧聽 ê port）ê 時，回 502 佮維護頁面。
# 維護頁面是 vhost.d/default 佮 COPY 入去 ê maintenance/，這个測試順紲驗證 COPY 有效。
. "$(dirname "$0")/../lib.sh"

create_app_backend -e VIRTUAL_HOST=down.ci.test -e VIRTUAL_PORT=81
sleep 5

assert_equal 502 "$(connect down.ci.test)" "down.ci.test"
curl -s -H 'Host: down.ci.test' http://localhost/ | grep -q 'Under Maintenance'
assert_equal 0 $? "down.ci.test 應該是維護頁面，毋過毋是"

remove_app_backends
exit $fail
