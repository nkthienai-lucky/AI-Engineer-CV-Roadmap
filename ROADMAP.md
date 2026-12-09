# Lộ trình phát triển — AI-Engineer-CV

Lộ trình xây dựng chuỗi dự án Computer Vision theo hướng **Production & Research-ready**, tập trung vào **MOD (Moving/Multi-Object Detection)**, **MOT/MTMC Tracking**, và **Edge AI Deployment** cho bài toán **Smart City / ITS / Sports**.

---

## Tổng quan các dự án

| Giai đoạn | Dự án | Trọng tâm kỹ thuật | Dataset chính | Trạng thái |
|---|---|---|---|---|
| **Project 1** | [`edge-mtmc-tracker`](https://github.com/nkthienai-lucky/edge-mtmc-tracker) | Edge-Cloud MTMC (v1 + v2 Phase A: Native Batched `FFmpeg NVDEC + TRT 10.16 FP16`, `MediaMTX` + `go2rtc` same-origin UI, `C-BIoU + NSA Kalman + CMC + MOG2` trong `crates/sct-rs` `PyO3`, Lazy Re-ID `512-dim f16` + `EdgeCropServer`, `NATS JetStream`, CPU-only `Central` + `Qdrant` + `SQLite WAL`, 4 Rules + `DualRateMOD`, `DecisionVerifier` `gemini-decision-1`/`openai_compat` + `global_id.merged`, `./ops/run_live_demo.sh`; M7 `$0` Cloudflare Cloud next) | `VisDrone-MOT` (SCT), `Synthehicle`, `CityFlow`, `Wildtrack` | **M6 (`v2` Phase A) Complete (`M0–M6` Done — M4 Soak `29.50 FPS/stream`; M5 `100%` FA Reduction; M6 Rust SCT `28.90x`, `max_diff 9.09e-13`, `B=4` `35.48 FPS/stream`, `18` Rust + `383` unit + `6/6` E2E PASS; M7 `$0` Cloud Next)** |
| **Project 2** | `smart-traffic-vn` *(Planned)* | Chuyên biệt hóa giao thông Việt Nam & **Data-Centric CV** (fine-tuning detector & Re-ID xe máy/người lái, active learning / hard-negative mining, góc xiên 10–15 FPS, Perspective-aware tracking, LPR Temporal Voting, đo tốc độ Homography) | `VisDrone-MOT` + tập `Vietnam Traffic` + video thực tế + Proxy Metrics | Planned |
| **Shared Phase** | `cv-edge-sdk` *(Planned after P2)* | Trích xuất thin Python package (`uv`/`pip`, tùy chọn binding `PyO3` Rust hot-path nếu cần) dùng chung từ P1 + P2 (`BaseDetector` ONNX/TRT, `C-BIoU + NSA Kalman`, `cv_logging` scrubbing/rate-limit); nối vào VMS chuẩn qua `MediaMTX` | — | Planned after P2 |
| **Project 3** | `open-vocab-video-analytics` *(Planned)* | **Multimodal VLM + Open-Vocabulary Grounding & Video Mask Tracking** (`SAM2` / `SigLIP` / small VLM distillation) cho phân tích sự kiện & truy vấn ngôn ngữ tự nhiên trên video | `SA-V`, `LVOS`, `Ref-Youtube-VOS`, `LVIS` | Planned |
| **Project 4** | `bev-3d-perception` *(Planned)* | Multi-Camera 3D Perception & Bird's-Eye-View Tracking trong nhà máy / khu đô thị | `AI City Challenge 3D`, `nuScenes-mini` / keyframes | Backlog |

---

## Nguyên tắc chung cho toàn bộ Workspace

1. **Đo lường định lượng làm gốc:** Mọi cải tiến thuật toán đều phải có **Ablation Study** so sánh với Baseline (`HOTA`, `IDF1`, `MOTA`, `IDSW`, `FPS`, `VRAM`) bằng chuẩn `TrackEval` (kèm MTMC evaluator cho bài toán đa camera).
2. **Không chỉ dừng ở Notebook:** Mỗi dự án phải đi trọn vòng đời từ thuật toán → tối ưu runtime (`ONNX` / `TensorRT`, `uv` ghim `Python 3.12`) → đóng gói dịch vụ (`Native WSL2 GPU Worker` + `Docker CPU Infra`, `FastAPI`, telemetry) → kiểm soát bản quyền (`AGPL-3.0` guardrails sau `BaseDetector`) → tài liệu kiến trúc, `LESSONS.md`, mã lỗi/log chuẩn ([CONVENTIONS.md](./CONVENTIONS.md)) và ADR đầy đủ.
3. **Không tự xây Monolith VMS:** Dùng `MediaMTX` làm tầng VMS Media Plane (ghép `go2rtc` nếu cần stream qua Cloudflare Tunnel) và giữ các repo AI xử lý độc lập theo đặc thù từng bài toán ([ADR-004](https://github.com/nkthienai-lucky/edge-mtmc-tracker/blob/main/docs/adr/ADR-004-vms-backbone-vs-standalone-cv-repos.md), [ADR-005](https://github.com/nkthienai-lucky/edge-mtmc-tracker/blob/main/docs/adr/ADR-005-rust-go-kornia-zerocopy-and-zero-cost-stack.md)).
4. **Chuyển giao domain minh bạch:** Khi áp dụng sang domain thực tế thiếu nhãn GT (như camera đường phố Việt Nam), kết hợp benchmark trên tập GT tương đồng gần nhất + đo **Proxy Metrics** trên video đích thay vì ước lượng cảm tính.
