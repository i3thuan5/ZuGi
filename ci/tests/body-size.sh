# 上傳大細：預設 1m，<domain>_location 會當調整。
# large.ci.test_location 干焦測試產生，無 commit。
# 兩个 image 攏愛 COPY 著 tsiah 有效，所以寫了愛閣 build；清 ê 時刣掉閣 build，恢復原狀。
. "$(dirname "$0")/../lib.sh"

echo 'client_max_body_size 10m;' > nginx/vhost.d/large.ci.test_location
docker compose up -d --build
assert_equal 0 $? "加 large.ci.test_location 了後 build 愛成功"
create_app_backend -e VIRTUAL_HOST=ok.ci.test
create_app_backend -e VIRTUAL_HOST=large.ci.test
sleep 5

assert_equal 413 "$(upload_2MB ok.ci.test)" "ok.ci.test POST 2MB（預設 1m）"
assert_equal 200 "$(upload_2MB large.ci.test)" "large.ci.test POST 2MB"

remove_app_backends
rm -f nginx/vhost.d/large.ci.test_location
docker compose up -d --build
exit $fail
