# AI-Engineer-CV-Roadmap

Hub lộ trình, quy chuẩn kiến trúc và danh mục dự án cho không gian làm việc **`AI-Engineer-CV`** (**Computer Vision, Multi-Object Tracking (MOT), Multi-Target Multi-Camera Tracking (MTMC), Edge AI & Smart City Video Analytics**).

Mỗi dự án là một **repository độc lập nằm ngang hàng** trong thư mục chứa `AI-Engineer-CV/` (`AI-Engineer-CV-Roadmap/`, `edge-mtmc-tracker/`, `smart-traffic-vn/`...) theo mô hình **Independent Polyrepos**, tách biệt hoàn toàn với nhánh hệ thống LLM ([edge-llm-gateway](https://github.com/nkthienai-lucky/edge-llm-gateway), [AI-Engineer-Roadmap](https://github.com/nkthienai-lucky/AI-Engineer-Roadmap)) và chỉ tích hợp lỏng qua API khi cần.

---

## Danh mục dự án

| Dự án | Trạng thái | Bài toán & Điểm nhấn kỹ thuật | Tài liệu |
|---|---|---|---|
| **[edge-mtmc-tracker](https://github.com/nkthienai-lucky/edge-mtmc-tracker)** | `M3 — Lazy Re-ID & Central MTMC (E3–E5) Done (-95.86% Re-ID, 8.40 KB/s/cam, Qdrant P95 6.03/6.25 ms, E5 IDF1 +3.73% / Town01-N +8.20%; Go/No-Go Diagnostic recorded; M4–M5 Pending)` | **Edge-Cloud Multi-Camera Multi-Target Tracking (MTMC) & Smart City Analytics**: Media Plane (`MediaMTX`) + Native WSL2 Multi-Stream Batched GPU Worker (`TensorRT 10.8+ FP16`, `CV-CUDA`/`Kornia`, `BaseDetector`) + Improved SCT (`C-BIoU`, `NSA Kalman`, `CMC`, `MOG2 MOD Gate`) + Lazy Quality-Aware Re-ID (`OnnxReIDEmbedder`/`ResNet34-VeRi776`, `512-dim float16`) + `NATS JetStream` + `Qdrant` Spatio-Temporal Graph & `k`-Reciprocal Re-ranking (`Constrained HAC`) + `FastAPI` + Anti-False-Alarm Rules *(v2 tùy chọn: Rust `edge-rs`, `$0` Cloudflare, `gemini-decision-1`)* | [README](https://github.com/nkthienai-lucky/edge-mtmc-tracker/blob/main/README.md) · [STATUS](https://github.com/nkthienai-lucky/edge-mtmc-tracker/blob/main/STATUS.md) · [LESSONS](https://github.com/nkthienai-lucky/edge-mtmc-tracker/blob/main/LESSONS.md) · [PRD](https://github.com/nkthienai-lucky/edge-mtmc-tracker/blob/main/docs/01-PRD-AND-SCOPE.md) · [Error/Runbooks](https://github.com/nkthienai-lucky/edge-mtmc-tracker/blob/main/docs/09-ERROR-CONVENTIONS-LOGGING-AND-RUNBOOKS.md) · [Tech Stack Matrix](https://github.com/nkthienai-lucky/edge-mtmc-tracker/blob/main/docs/11-FINAL-TECH-STACK-DECISION-MATRIX.md) |

> Xem lộ trình tổng thể các dự án CV tiếp theo tại [ROADMAP.md](./ROADMAP.md) và quy chuẩn chung toàn workspace (Mã lỗi, Log, VMS Policy) tại [CONVENTIONS.md](./CONVENTIONS.md).

---

## Môi trường phát triển & Baseline phần cứng

| Thành phần | Thông số cục bộ đã xác nhận | Ghi chú triển khai CV / Edge |
|---|---|---|
| **GPU** | `NVIDIA GeForce RTX 5060` (`8,151 MiB` VRAM, Blackwell `sm_120`) | Dùng để fine-tune, build TensorRT `10.8+` `FP16`/`INT8` engine và chạy **1 Native WSL2 Multi-Stream Batched GPU Worker** |
| **CPU / RAM** | `Intel(R) Core(TM) i7-10700` (16 threads), `23 GiB` RAM (`~16 GiB` khả dụng) | Chạy Docker CPU infra (`MediaMTX`, `NATS JetStream`, `Qdrant`, `FastAPI` Central Server) *(Docker WSL2 hiện chỉ có runtime `runc`, không chạy GPU container `--gpus all`)* |
| **Toolchain** | `uv` (ghim **`Python 3.12`**, host có `3.14.4`), `Docker (runc)`, `rustc 1.100.0`, `go 1.26.8`, `ffmpeg 8.0.1 (cuda)`, `cloudflared` | Môi trường Python tách qua `uv` ghim `3.12.16` để ổn định wheel CUDA `12.8+`/TRT/`TrackEval` trên Blackwell (`sm_120`) |

---

## Quy ước tổ chức & Independent Polyrepos (Option B)

- Workspace áp dụng mô hình **Independent Polyrepos + Roadmap Hub Repo** (không lồng `.git`): thư mục gốc `AI-Engineer-CV/` là thư mục chứa thuần (không có `.git`), bên trong gồm repo Hub `AI-Engineer-CV-Roadmap/` nằm ngang hàng với từng repo dự án độc lập (`edge-mtmc-tracker/`, `smart-traffic-vn/`...).
- Không dùng Git Submodules vì trên giao diện web GitHub, đường dẫn Markdown trỏ sâu vào bên trong submodule (`./subrepo/docs/...`) sẽ trả về `404` và phát sinh nhiễu commit cập nhật SHA; thay vào đó, repo `AI-Engineer-CV-Roadmap` liên kết trực tiếp tới từng repo qua URL GitHub đầy đủ.
