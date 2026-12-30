# ZuGi
用nginx-proxy个docker管理virtual host。

## 用法

```bash
docker compose up -d --build
```

## 基本名詞說明

### Virtual Host
- 無共樣domain name，對應同IP無共樣服務。

#### 好處
- 全部服務做得放共樣主機。
- 全部服務獨立，毋使因為有新服務，愛調整網址。

#### 做法
用[nginx-proxy](https://github.com/nginx-proxy/nginx-proxy)，設定在`docker-compose.yml`。

### Let's Encrypt
- 自動簽SSL憑證，符合資安加密需求。
- 自動轉https服務。

#### 做法
用[acme-companion](https://github.com/nginx-proxy/acme-companion)，設定在`docker-compose.yml`。

### 容器架構
- `nginx-proxy`：官方nginx，對外開80、443。無掛Docker socket。
- `nginx-proxy-dockergen`：[docker-gen](https://github.com/nginx-proxy/nginx-proxy/blob/main/docs/README.md#separate-containers)，看Docker事件產生nginx設定，通知`nginx-proxy` reload。
- `nginx-proxy-acme`：acme-companion，簽SSL憑證。
- Kan-na `nginx-proxy-dockergen` 佮 `nginx-proxy-acme`有連 Docker socket，攏是唯讀。而且這 2 container bē hōo 外口直接連。

#### 注意
- `nginx-proxy-dockergen`負責產生動態設定，所以會影響nginx設定的環境變數（親像`ENABLE_HTTP2`、`TRUST_DOWNSTREAM_PROXY`），愛設佇`nginx-proxy-dockergen`。
- ZuGi ê nginx設定（`server_tokens`、`proxy_read_timeout`等）佇`nginx/zugi.d/`，build ê時COPY入去`/etc/nginx/zugi.d/`。
- `client_max_body_size`無設全域，用nginx預設1m。需要較大ê domain，看[個別 domain 調整上傳大細](#個別-domain-調整上傳大細)。

### 維護頁面
- 後端服務出現 502 的時，自動顯示「網站維護中 (502)」。
- 容器停去、網域無對應的 virtual host 時，HTTP 會顯示「網站維護中 (503)」，狀態碼猶原是 503。
- HTTP 狀態碼猶原是原本的 502 抑是 503，予搜尋引擎佮監控工具知影這是暫時性的問題。

#### 注意
- `nginx/vhost.d/` kan-na會使用`default`佮`<domain>_location`。`vhost.d/<domain>`會取代`default`，彼个domain就無維護頁面。
- 後端家己回傳的502，嘛會換做維護頁面。
- `nginx/Dockerfile` kah `nginx/Dockerfile.dockergen` 攏會 COPY `nginx/vhost.d/`。docker-gen若看bē tio̍h這个目錄，就袂kā維護頁面、個別domain ê設定加入去。
- 503 頁面佇 build 時用同一份維護頁產生。`html_data` 猶原會保存原本的 ACME challenge 檔案。

### 個別 domain 調整上傳大細

預設 1m。需要較大 ê domain，佇 `nginx/vhost.d/` 加 `<domain>_location`：

```nginx
# nginx/vhost.d/<domain>_location
client_max_body_size 10G;
proxy_request_buffering off;   # gradio 抑是 client_max_body_size 1G 以上建議設 off
```

#### 注意
- 改了後愛 `docker compose up -d --build`。
- 拄著 413，看 `docker compose logs nginx-proxy` ê `client intended to send too large body: N bytes`，就知影實際愛偌大。

### 其他文件
苗栗話用个virtual host，完整英文[文件](https://github.com/nginx-proxy/acme-companion#readme)。
