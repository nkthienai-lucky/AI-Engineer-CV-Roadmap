# CONVENTIONS — AI-Engineer-CV

Bộ quy chuẩn kỹ thuật dùng chung cho mọi repository anh em nằm trong thư mục workspace `AI-Engineer-CV/` nhằm đảm bảo tính đồng bộ production-grade giữa các bài toán mà không cần gộp thành một Monolith nặng nề.

---

## 1. Cấu trúc tài liệu bắt buộc trong mỗi Repo dự án

Mỗi repo dự án anh em trong `AI-Engineer-CV/` (như `edge-mtmc-tracker/`, `smart-traffic-vn/`, `open-vocab-video-analytics/`) **bắt buộc** có ngay từ Milestone `M0` bộ khung gọn nhẹ (tránh viết spec quá cồng kềnh trước khi chạy baseline), rồi hoàn thiện runbook/hợp đồng chi tiết sau `M2–M4`:

| File / Thư mục | Mục đích | Thời điểm hoàn thiện |
|---|---|---|
| `README.md` | Tổng quan kiến trúc, sơ đồ luồng (Mermaid), hướng dẫn chạy & mục lục docs | `M0` (cập nhật dần) |
| `STATUS.md` | Trạng thái milestone và **Benchmark Ledger** (tuyệt đối chỉ điền số đo thật sau khi chạy) | `M0` |
| `LESSONS.md` | Nhật ký bài học thực thi (`YYYY-MM-DD [SUCCESS\|WARNING\|FAILURE]`: What happened / Why / Next time) | `M0` (ghi khi có sự cố/benchmark) |
| `docs/01-PRD-AND-SCOPE.md` | Đặc tả bài toán gọn (1–2 trang), Goals/Non-Goals, KPI định lượng & Milestone | `M0` |
| `docs/adr/ADR-*.md` | Architecture Decision Records ghi lại lý do chọn/bỏ từng phương án | `M0` (thêm khi chốt kiến trúc) |
| `docs/` chi tiết & Runbooks (`09-ERROR-CONVENTIONS-...`) | Công thức thuật toán, tối ưu Edge, hợp đồng dữ liệu, mã lỗi & Runbook sự cố | Phác thảo `M0`, chốt sau `M2–M4` |
| `.github/workflows/ci.yml` & `.github/PULL_REQUEST_TEMPLATE.md` | Hard gate CI trên GitHub Actions khớp `./ops/verify.sh` & mẫu Pull Request chuẩn | `M1` |

---

## 2. Quy chuẩn Mã lỗi & Structured Logging

- **Mã lỗi thống nhất:** `CV_<SUBSYSTEM>_<3-DIGIT>` (ví dụ `CV_INGEST_001`, `CV_MODEL_003`, `CV_TRACK_001`, `CV_MTMC_002`, `CV_BUS_001`, `CV_RULE_001`, `CV_API_002`, `CV_CLOUD_001`).
- **Structured JSON Logs:** Mọi service (`Python/FastAPI`, hoặc `Rust/Go/TypeScript` mở rộng ở v2) ghi log 1 dòng JSON ra `stdout` gồm tối thiểu `ts_iso`, `level`, `service`, `cam_id`, `error_code`, `msg`, `suppressed_count`.
- **Rate-Limited Error Aggregation:** Không spam log theo từng frame (`15–30 FPS`); mọi lỗi lặp trong vòng lặp video phải gộp theo khóa `(cam_id, error_code)` tối đa 1 log / `10s`.
- **Credential Scrubbing:** Bắt buộc che mật khẩu/token trong URL RTSP (`rtsp://***:***@...`), `NATS` creds/JWT, `MQTT` credentials, `Qdrant` API key, `Cloudflare` tokens, `GEMINI_API_KEY`, `Postgres/Valkey` DSN và Bearer tokens trước khi ghi log.

*(Xem đặc tả đầy đủ tại [edge-mtmc-tracker/docs/09-ERROR-CONVENTIONS-LOGGING-AND-RUNBOOKS.md](https://github.com/nkthienai-lucky/edge-mtmc-tracker/blob/main/docs/09-ERROR-CONVENTIONS-LOGGING-AND-RUNBOOKS.md).)*

---

## 3. Chính sách VMS & Tái sử dụng Code (No Monolith VMS)

Theo [ADR-004](https://github.com/nkthienai-lucky/edge-mtmc-tracker/blob/main/docs/adr/ADR-004-vms-backbone-vs-standalone-cv-repos.md):

1. **Không tự xây dựng Monolith VMS Backbone:** Dùng VMS mã nguồn mở chuyên dụng như **`MediaMTX`** cho tầng thu/phát/lưu video RTSP/WebRTC/HLS; các repo AI chỉ kết nối qua giao thức chuẩn (`RTSP`, `NATS JetStream` / `Valkey`, `REST/WebSocket`).
2. **Giữ các hệ thống xử lý AI tách repo theo bài toán:** Mỗi domain (`MTMC`, `Giao thông VN`, `Open-Vocab Video Analytics`, `3D BEV`) là một standalone repository độc lập (Option B) với pipeline dữ liệu, bộ benchmark và dependency CUDA/PyTorch riêng để tránh xung đột và tối ưu sâu cho từng bài toán.
3. **Rule of Two/Three cho SDK dùng chung:** Chỉ trích xuất phần code thật sự lặp lại (`BaseDetector`, `C-BIoU`, `NSA Kalman`, `cv_logging`) thành thư viện **Python (`uv`/`pip`)** nhẹ **`cv-edge-sdk`** sau khi hoàn thành **Project 2** (có thể bọc thêm `PyO3` Rust hot-path nếu cần, tránh bảo trì 2 bản thuật toán rời).

---

## 4. Kỷ luật Git, Bản quyền & Đánh giá Thực nghiệm

- **Git cục bộ sạch sẽ:** Thiết lập `user.name` và `user.email` cục bộ ngay khi `git init -b main`; bỏ qua datasets, videos, checkpoints (`.pt`, `.onnx`, `.engine`) và `.venv/` trong `.gitignore`.
- **Trung thực số liệu:** Không ước lượng hay điền sẵn số `HOTA`, `IDF1`, `FPS`, `VRAM` vào `STATUS.md` khi chưa chạy `TrackEval` (hoặc MTMC evaluator) / benchmark script trên phần cứng thực tế.
- **Postmortem bắt buộc:** Mọi lỗi `P0`/`P1`, lỗi im lặng CV hoặc bẫy môi trường (`sm_120`, `INT8` drop, clock skew) đều phải ghi vào `LESSONS.md` kèm test hồi quy tương ứng (tách bạch ghi chú nghiên cứu trước khi code khỏi nhật ký sự cố thực thi).
- **Ranh giới bản quyền & Bảo mật dữ liệu:** Tách model `AGPL-3.0` (`Ultralytics`) khỏi lõi bằng `BaseDetector` (`ONNX/TRT`) để đổi sang `RT-DETR`/`DEIMv2-Nano` (`Apache-2.0`) khi thương mại hóa; mọi crate Rust (nếu dùng ở v2) bắt buộc bật `rustls` (cấm `openssl-sys`); và mọi Cloud AI API ngoài biên bắt buộc bật chốt `PRIVACY_MODE=strict`.

---

## 5. Quy trình Pull Request, CI/CD, Code Review & Merge (Team Standard)

Quy chuẩn bắt buộc cho mọi repository trong `AI-Engineer-CV/` nhằm kết hợp **Layer 6 (CI + Branch Protection)** và **Layer 7 (Review đối kháng có chủ đích)**:

### 5.1. Lớp cưỡng chế tự động (Layer 6 — Branch Protection + CI)

- **Bảo vệ `main` trên GitHub:** Cấm đẩy commit trực tiếp lên `main` (`GH006`); mọi thay đổi bắt buộc đi qua Pull Request và đạt đủ **Required Status Checks** xanh.
- **Quy chuẩn `.github/workflows/ci.yml`:**
  - Chỉ trigger trên `push: branches: [main]` và `pull_request: branches: [main]` (không lặp `"feat/**"` trong `push` để tránh chạy trùng 2 lần cho cùng một PR).
  - Bật `concurrency: { group: ${{ github.workflow }}-${{ github.ref }}, cancel-in-progress: true }` để hủy run cũ khi đẩy commit sửa review.
  - Bật cache phụ thuộc (`astral-sh/setup-uv` với `enable-cache: true`, kèm `Swatinem/rust-cache@v2` nếu repo có crate Rust).
  - Chạy đúng `./ops/verify.sh` khớp 1:1 với cổng kiểm chứng local.
- **Repo Hub docs-only (`AI-Engineer-CV-Roadmap`):** `./ops/verify.sh` chạy `python3 ops/check_docs.py` (thuần stdlib, không cần `uv`/`pip`) để kiểm tra (1) mọi link/anchor tương đối trong `*.md` trỏ tới file/heading tồn tại, (2) không lọt mẫu secrets (AWS/GitHub/Anthropic/OpenAI/Google/Slack key, private key, JWT, credential trong URL, gán cứng `token/secret/password`), (3) không còn merge-conflict marker. Chạy local: `./ops/verify.sh` (hoặc `python3 ops/check_docs.py --self-test` để chạy riêng bộ test của checker); CI `.github/workflows/ci.yml` chạy đúng lệnh này.
- **Mẫu PR chuẩn:** Dùng [.github/PULL_REQUEST_TEMPLATE.md](./.github/PULL_REQUEST_TEMPLATE.md) và nhân bản sang từng repo dự án.

### 5.2. Quy trình 6 bước chuẩn team (Layer 7)

| Bước | Hành động bắt buộc | Cổng kiểm soát |
|---|---|---|
| **1. Branching** | Tách nhánh mới từ `origin/main` mới nhất theo prefix `feat/<scope>`, `fix/<scope>`, `docs/<scope>`, `refactor/<scope>`, `chore/<scope>` | Cấm code/commit trực tiếp trên `main` |
| **2. Local Gate** | Chạy `./ops/verify.sh` (format, lint/`TID251`, `mypy --strict`, unit/parity tests, `cargo test` & `Cargo.lock`) | PASS 100% trước khi `git push` |
| **3. Open PR** | `git push -u origin <branch>` và mở PR vào `main`, điền đủ [.github/PULL_REQUEST_TEMPLATE.md](./.github/PULL_REQUEST_TEMPLATE.md) | Chỉ ghi log/số đo thực tế |
| **4. CI Green** | Theo dõi GitHub Actions (`gh pr checks <PR> --watch`) cho tới khi toàn bộ Required Status Checks xanh | Cấm merge khi CI đỏ hoặc pending |
| **5. Independent Review & Sign-off** | Thực hiện **1 lượt review đối kháng độc lập** trên `gh pr diff <PR>` (soi logic, edge case, parity, import/license boundary, độ trung thực docs/số liệu), comment finding trực tiếp lên PR, vá từng finding bằng commit mới trên cùng nhánh và chờ CI xanh lại | **Dừng chờ chủ repo (owner) duyệt trước khi merge** (trừ khi đã ủy quyền rõ cho PR đó) |
| **6. Merge & Cleanup** | Chọn đúng chiến lược merge, xóa nhánh trên remote & local, kéo `main` về sạch (`git pull --ff-only origin main`) | Không dùng `--admin` bypass cho việc thường ngày |

- **Quy tắc chọn kiểu Merge:**
  - **Merge commit (`--merge`)** cho PR feature/milestone có ghi cụ thể Git SHA trong `STATUS.md` / `LESSONS.md` (giữ nguyên SHA tham chiếu trên lịch sử `main`).
  - **Squash (`--squash`)** cho PR nhỏ đơn mục đích (`fix`, `docs`, `chore`) không tham chiếu SHA trung gian.
- **Ngoại lệ khẩn cấp:** Không dùng `--admin` để bỏ qua PR/CI trong quy trình bình thường; chỉ dùng cho hotfix khẩn cấp khi hạ tầng CI gặp sự cố và bắt buộc ghi hậu kiểm vào `LESSONS.md`.
