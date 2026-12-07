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
