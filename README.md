# AI-Engineer-CV-Roadmap

Hub lộ trình, quy chuẩn kiến trúc và danh mục dự án cho không gian làm việc **`AI-Engineer-CV`** (**Computer Vision, Multi-Object Tracking (MOT), Multi-Target Multi-Camera Tracking (MTMC), Edge AI & Smart City Video Analytics**).

Mỗi dự án là một **repository độc lập nằm ngang hàng** trong thư mục chứa `AI-Engineer-CV/` (`AI-Engineer-CV-Roadmap/`, `edge-mtmc-tracker/`, `smart-traffic-vn/`...) theo mô hình **Independent Polyrepos**, tách biệt hoàn toàn với nhánh hệ thống LLM ([edge-llm-gateway](https://github.com/nkthienai-lucky/edge-llm-gateway), [AI-Engineer-Roadmap](https://github.com/nkthienai-lucky/AI-Engineer-Roadmap)) và chỉ tích hợp lỏng qua API khi cần.

---

## Danh mục dự án

| Dự án | Trạng thái | Bài toán & Điểm nhấn kỹ thuật | Tài liệu |
|---|---|---|---|
| **[edge-mtmc-tracker](https://github.com/nkthienai-lucky/edge-mtmc-tracker)** | `M0–M7 (Full v1 + v2) Complete (M4 Soak 29.50 FPS/stream; M5 100% Controlled FA Reduction; M6 Rust PyO3 SCT 28.90x speedup / max_diff 9.09e-13 / B=4 35.48 FPS/stream; M7 $0 Cloudflare Workers+D1+Vectorize+Tunnel+Grafana OTLP Live @ https://edge-mtmc-cloud.khackho01125.workers.dev; 18 Rust + 412 Python unit + 17 Worker + 7/7 E2E PASS)` | **Edge-Cloud Multi-Camera Multi-Target Tracking (MTMC) & Smart City Analytics**: Media Plane (`MediaMTX` + `go2rtc` same-origin UI) + Native WSL2 Multi-Stream Batched GPU Worker (`FFmpeg NVDEC`, `TensorRT 10.16 FP16`, `BaseDetector`) + Dual-Engine SCT (`C-BIoU`, `NSA Kalman`, `CMC`, `MOG2 MOD Gate`, `crates/sct-rs` `PyO3 0.28`) + Lazy Quality-Aware Re-ID (`ResNet34-VeRi776`, `512-dim f16`) & On-Demand `EdgeCropServer` + `NATS JetStream` + CPU-only `Central` (`Qdrant`, `SQLite WAL`, 4-Rule Anti-FA/`DualRateMOD`, `DecisionVerifier`, `CloudSyncBridge` HMAC-SHA256, `GrafanaOtlpExporter`) + `$0/tháng` Cloudflare Control Plane (`cloud/worker/` Workers + Static Assets + D1 + Vectorize + `cloudflared` Tunnel) | [README](https://github.com/nkthienai-lucky/edge-mtmc-tracker/blob/main/README.md) · [STATUS](https://github.com/nkthienai-lucky/edge-mtmc-tracker/blob/main/STATUS.md) · [LESSONS](https://github.com/nkthienai-lucky/edge-mtmc-tracker/blob/main/LESSONS.md) · [PRD](https://github.com/nkthienai-lucky/edge-mtmc-tracker/blob/main/docs/01-PRD-AND-SCOPE.md) · [Error/Runbooks](https://github.com/nkthienai-lucky/edge-mtmc-tracker/blob/main/docs/09-ERROR-CONVENTIONS-LOGGING-AND-RUNBOOKS.md) · [Tech Stack Matrix](https://github.com/nkthienai-lucky/edge-mtmc-tracker/blob/main/docs/11-FINAL-TECH-STACK-DECISION-MATRIX.md) |
| **[smart-traffic-vn](https://github.com/nkthienai-lucky/smart-traffic-vn)** | `M0 Complete (Architecture, PRD, Drive & Kaggle Dataset Inventory, All-Nano Design & ADRs Complete; M1 Pending)` | **All-Nano Edge Vietnamese Traffic Analytics, LPR & Data-Centric CV**: All-Nano Cascade (`<=3M` params/stage: `YOLO11n`/`DEIMv2-Nano`, 4-Corner `YOLO11n-pose` LPD `LpD/LpV`, `CCT-XS`/`CRNN-Nano` OCR) + Perspective-Aware `C-BIoU + NSA Kalman` + Lazy Best-Zone LPR Temporal Voting & VN Regex + Homography Speed (Far-Field Guard) + Dual Edge Runtime (`GPU TRT FP16` & `CPU/NPU ONNX/OpenVINO` + Adaptive Stride) + Data-Centric Active Learning (`VID_2107`, `VID_1908`, Kaggle LPD/LPR) | [README](https://github.com/nkthienai-lucky/smart-traffic-vn/blob/main/README.md) · [STATUS](https://github.com/nkthienai-lucky/smart-traffic-vn/blob/main/STATUS.md) · [LESSONS](https://github.com/nkthienai-lucky/smart-traffic-vn/blob/main/LESSONS.md) · [PRD](https://github.com/nkthienai-lucky/smart-traffic-vn/blob/main/docs/01-PRD-AND-SCOPE.md) · [Datasets](https://github.com/nkthienai-lucky/smart-traffic-vn/blob/main/docs/03-DATASETS-AND-BENCHMARKS.md) · [Algorithms](https://github.com/nkthienai-lucky/smart-traffic-vn/blob/main/docs/04-ALGORITHMS-AND-NANO-MODELS.md) |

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
