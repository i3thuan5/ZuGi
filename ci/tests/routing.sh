# 代理照 VIRTUAL_HOST 轉、NETWORK_ACCESS=internal 擋外口、無 vhost ê domain 回 503。
. "$(dirname "$0")/../lib.sh"

create_app_backend -e VIRTUAL_HOST=ok.ci.test
create_app_backend -e VIRTUAL_HOST=internal.ci.test -e NETWORK_ACCESS=internal
sleep 5

assert_equal 200 "$(connect ok.ci.test)" "ok.ci.test GET"
assert_equal 403 "$(connect internal.ci.test)" "internal.ci.test"
assert_equal 503 "$(connect unknown.ci.test)" "unknown.ci.test"

remove_app_backends
exit $fail
