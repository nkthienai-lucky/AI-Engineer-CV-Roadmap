# CONVENTIONS — AI-Engineer-CV

Bộ quy chuẩn kỹ thuật dùng chung cho mọi repository trong workspace `AI-Engineer-CV` nhằm đảm bảo tính đồng bộ production-grade giữa các bài toán mà không cần gộp thành một Monolith nặng nề.

---

## 1. Cấu trúc tài liệu bắt buộc trong mỗi Sub-Repo

Mỗi dự án con (như `edge-mtmc-tracker/`, `smart-traffic-vn/`, `football-tactical-track/`) **bắt buộc** có ngay từ Milestone `M0`:

| File / Thư mục | Mục đích |
|---|---|
| `README.md` | Tổng quan kiến trúc, sơ đồ luồng (Mermaid), hướng dẫn chạy & mục lục docs |
| `STATUS.md` | Trạng thái milestone và **Benchmark Ledger** (tuyệt đối chỉ điền số đo thật sau khi chạy) |
| `LESSONS.md` | Nhật ký bài học append-only (`YYYY-MM-DD [SUCCESS\|WARNING\|FAILURE]`: What happened / Why / Next time) |
| `docs/01-PRD-AND-SCOPE.md` .. | Đặc tả kỹ thuật, công thức thuật toán, tối ưu Edge, hợp đồng dữ liệu, kiểm thử |
| `docs/09-ERROR-CONVENTIONS-LOGGING-AND-RUNBOOKS.md` (hoặc tương đương) | Chuẩn mã lỗi, cấu trúc log JSON, phát hiện lỗi im lặng & Runbook sự cố |
| `docs/adr/ADR-*.md` | Architecture Decision Records ghi lại lý do chọn/bỏ từng phương án |

---

## 2. Quy chuẩn Mã lỗi & Structured Logging

- **Mã lỗi thống nhất:** `CV_<SUBSYSTEM>_<3-DIGIT>` (ví dụ `CV_INGEST_001`, `CV_MODEL_003`, `CV_TRACK_001`, `CV_MTMC_002`, `CV_BUS_001`, `CV_RULE_001`, `CV_API_002`).
- **Structured JSON Logs:** Mọi service Python/FastAPI ghi log 1 dòng JSON ra `stdout` gồm tối thiểu `ts_iso`, `level`, `service`, `cam_id`, `error_code`, `msg`, `suppressed_count`.
- **Rate-Limited Error Aggregation:** Không spam log theo từng frame (`15–30 FPS`); mọi lỗi lặp trong vòng lặp video phải gộp theo khóa `(cam_id, error_code)` tối đa 1 log / `10s`.
- **Credential Scrubbing:** Bắt buộc che mật khẩu trong URL RTSP (`rtsp://***:***@...`), Redis/Postgres DSN và Bearer tokens trước khi ghi log.

*(Xem đặc tả đầy đủ tại [edge-mtmc-tracker/docs/09-ERROR-CONVENTIONS-LOGGING-AND-RUNBOOKS.md](./edge-mtmc-tracker/docs/09-ERROR-CONVENTIONS-LOGGING-AND-RUNBOOKS.md).)*

---

## 3. Chính sách VMS & Tái sử dụng Code (No Monolith VMS)

Theo [ADR-004](./edge-mtmc-tracker/docs/adr/ADR-004-vms-backbone-vs-standalone-cv-repos.md):

1. **Không tự xây dựng Monolith VMS Backbone:** Dùng VMS mã nguồn mở chuyên dụng như **`MediaMTX`** cho tầng thu/phát/lưu video RTSP/WebRTC/HLS; các repo AI chỉ kết nối qua giao thức chuẩn (`RTSP`, `Redis Streams`, `REST/WebSocket`).
2. **Giữ các hệ thống xử lý AI tách repo theo bài toán:** Mỗi domain (`MTMC`, `Giao thông VN`, `Bóng đá 2D`, `3D BEV`) có pipeline dữ liệu, bộ benchmark và dependency CUDA/PyTorch riêng để tránh xung đột và tối ưu sâu cho từng bài toán.
3. **Rule of Two/Three cho SDK dùng chung:** Chỉ trích xuất phần code thật sự lặp lại (`BaseDetector`, `C-BIoU`, `NSA Kalman`, `cv_logging`) thành thư viện nhẹ **`cv-edge-sdk`** sau khi hoàn thành **Project 2**.

---

## 4. Kỷ luật Git & Đánh giá Thực nghiệm

- **Git cục bộ sạch sẽ:** Thiết lập `user.name` và `user.email` cục bộ ngay khi `git init -b main`; bỏ qua datasets, videos, checkpoints (`.pt`, `.onnx`, `.engine`) trong `.gitignore`.
- **Trung thực số liệu:** Không ước lượng hay điền sẵn số `HOTA`, `IDF1`, `FPS`, `VRAM` vào `STATUS.md` khi chưa chạy `TrackEval` hoặc benchmark script trên phần cứng thực tế.
- **Postmortem bắt buộc:** Mọi lỗi `P0`/`P1`, lỗi im lặng CV hoặc bẫy môi trường (`sm_120`, `INT8` drop, clock skew) đều phải ghi vào `LESSONS.md` kèm test hồi quy tương ứng.
