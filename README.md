# OpenClaw + Ollama (Docker Compose)

Stack chạy [OpenClaw](https://openclaw.ai) với **Ollama** làm provider model, dùng Docker Compose trên Windows (Docker Desktop) hoặc Linux.

## Yêu cầu

- [Docker](https://docs.docker.com/get-docker/) và Docker Compose v2
- Khoảng vài GB dĩa cho image và model Ollama

## Cấu trúc

| Thành phần | Mô tả |
|------------|--------|
| **openclaw** | Ubuntu + Node.js + CLI OpenClaw; khởi động **SSH** và **OpenClaw Gateway** (`openclaw gateway run --force`) |
| **ollama** | Image `ollama/ollama`, lưu model trong volume |

## Chạy nhanh

```bash
cd /path/to/openclaw
docker compose up -d --build
```

Tải model (ví dụ):

```bash
docker exec -it ollama ollama pull llama3.1
```

Xem log gateway:

```bash
docker logs openclaw --tail 50 -f
```

Khi ổn định, log sẽ có dòng tương tự: `listening on ws://0.0.0.0:18789`.

## Cổng

| Cổng | Dịch vụ |
|------|---------|
| **18789** | OpenClaw Gateway (WebSocket); Control UI nếu bật trong config |
| **11434** | Ollama API |
| **22** | SSH vào container `openclaw` (mặc định root có mật khẩu trong `Dockerfile` — **đổi ngay** nếu expose ra LAN) |

## Volume & dữ liệu

- `./openclaw-data` → `/root/.openclaw` — cấu hình, workspace, agents, credentials, v.v.
- `./ollama-data` → `/root/.ollama` — model và cache Ollama

**Lưu ý (Windows + Docker):** không bind-mount **một file** `openclaw.json` riêng lẻ; mount **cả thư mục** `./openclaw-data` như trong `docker-compose.yml`. OpenClaw ghi config kiểu atomic rename; mount file đơn thường gây lỗi `EBUSY: resource busy or locked`.

## Biến môi trường

Trong `docker-compose.yml`, service `openclaw` có:

- `OLLAMA_HOST=http://ollama:11434` — Ollama trong cùng network Docker.

Trong `openclaw-data/openclaw.json`, `models.providers.ollama.baseUrl` nên trỏ tới `http://ollama:11434` khi chạy trong compose.

## Cấu hình

File chính: `openclaw-data/openclaw.json` (đồng bộ với `/root/.openclaw/openclaw.json` trong container).

Sau khi chỉnh, có thể cần restart:

```bash
docker compose restart openclaw
```

Tham khảo schema và tùy chọn mới nhất: [OpenClaw docs](https://docs.openclaw.ai).

## SSH vào container

```bash
ssh root@127.0.0.1 -p 22
```

Mật khẩu mặc định được set trong `Dockerfile` (`chpasswd`). **Nên đổi** trước khi mở cổng 22 ra ngoài.

## Gỡ lỗi thường gặp

### `gateway closed (1006)` / không kết nối được `ws://127.0.0.1:18789`

Gateway phải đang chạy trong container. Image được build với entrypoint gọi `openclaw gateway run --force`. Kiểm tra:

```bash
docker logs openclaw
```

### Cổng 18789 đã bị chiếm trên Windows

Docker Desktop hoặc process khác có thể đang dùng `18789`. Đổi mapping trong `docker-compose.yml`, ví dụ:

```yaml
ports:
  - "18790:18789"
```

Rồi truy cập UI/client theo cổng host mới.

### Lỗi ghi `openclaw.json` (EBUSY / rename)

Dùng mount thư mục `./openclaw-data:/root/.openclaw` như hiện tại, không mount riêng file JSON.

## Tài liệu

- [OpenClaw](https://openclaw.ai)
- Cài đặt CLI trên máy host (không bắt buộc khi chỉ dùng Docker): script cài đặt Linux trong container tương tự `curl -fsSL https://openclaw.ai/install.sh | bash`

## Giấy phép

Tuân theo giấy phép của các dự án upstream (OpenClaw, Ollama, Ubuntu, v.v.).

# use gemini model
`npm install -g @google/gemini-cli`
`openclaw agents add gemini`
`openclaw agents set-default gemini`
`openclaw dashboard`
`openclaw dashboard`

 # Chỉnh sửa cấu hình (Sử dụng Nano):
    nano /root/.openclaw/openclaw.json
    
    (Sửa loopback thành lan và thêm đoạn controlUi bên dưới)
        "port": 18789,
    "mode": "local",
    "bind": "lan",
    "controlUi": {
          "enabled": true,
          "allowedOrigins": ["http://localhost:18789"]
    }