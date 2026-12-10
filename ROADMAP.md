# Lộ trình phát triển — AI-Engineer-CV

Lộ trình xây dựng chuỗi dự án Computer Vision theo hướng **Production & Research-ready**, tập trung vào **MOD (Moving/Multi-Object Detection)**, **MOT/MTMC Tracking**, và **Edge AI Deployment** cho bài toán **Smart City / ITS / Sports**.

---

## Tổng quan các dự án

| Giai đoạn | Dự án | Trọng tâm kỹ thuật | Dataset chính | Trạng thái |
|---|---|---|---|---|
| **Project 1** | [`edge-mtmc-tracker`](https://github.com/nkthienai-lucky/edge-mtmc-tracker) | Edge-Cloud MTMC (Full v1 + v2: Native Batched `FFmpeg NVDEC + TRT 10.16 FP16`, `MediaMTX` + `go2rtc` UI, `C-BIoU + NSA Kalman + CMC + MOG2` trong `crates/sct-rs` `PyO3`, Lazy Re-ID `512-dim f16` + `EdgeCropServer`, `NATS JetStream`, CPU `Central` + `Qdrant` + `SQLite WAL`, 4 Rules + `DualRateMOD`, `DecisionVerifier` + `global_id.merged`, `CloudSyncBridge` HMAC-SHA256 + `GrafanaOtlpExporter`, `$0/tháng` Cloudflare Control Plane Workers/D1/Vectorize + `cloudflared` Tunnel) | `VisDrone-MOT` (SCT), `Synthehicle`, `CityFlow`, `Wildtrack` | **M7 (`v2` Phase B — Full v1 + v2) Complete (`M0–M7` Done — M4 Soak `29.50 FPS/stream`; M5 `100%` FA Reduction; M6 Rust SCT `28.90x`, `max_diff 9.09e-13`, `B=4` `35.48 FPS/stream`; M7 Live Cloud `https://edge-mtmc-cloud.khackho01125.workers.dev`; `18` Rust + `412` unit + `17` Worker + `7/7` E2E PASS)** |
| **Project 2** | [`smart-traffic-vn`](https://github.com/nkthienai-lucky/smart-traffic-vn) | All-Nano Edge Vietnamese Traffic Analytics & Data-Centric CV (`YOLO11n`/`DEIMv2-Nano` `<=3M` params, Perspective-Aware `C-BIoU + NSA Kalman`, 4-Corner LPD `LpD/LpV` + `CCT-XS`/`CRNN-Nano` LPR Temporal Voting & VN Regex, Homography Speed + Anti-FA Rules, Profile GPU `TRT FP16` & CPU/NPU `ONNX/OpenVINO` + Adaptive Stride) | Drive `VID_2107` (`14.3 GB`) & `VID_1908` (`14.5 GB`), Kaggle `duydieunguyen/licenseplates`, `wirqhuy/vietnamese-license-plate-ocr` + `VisDrone2019-MOT` + Proxy Metrics | **M0 Complete + M1 Spec Ready** (`README`, `STATUS`, `LESSONS`, `docs/01..05`, `ADR-001..004`, `M1 Spec`) |
| **Shared Phase** | `cv-edge-sdk` *(Planned after P2)* | Trích xuất thin Python package (`uv`/`pip`, tùy chọn binding `PyO3` Rust hot-path nếu cần) dùng chung từ P1 + P2 (`BaseDetector` ONNX/TRT, `C-BIoU + NSA Kalman`, `cv_logging` scrubbing/rate-limit); nối vào VMS chuẩn qua `MediaMTX` | — | Planned after P2 |
| **Project 3** | `open-vocab-video-analytics` *(Planned)* | **Multimodal VLM + Open-Vocabulary Grounding & Video Mask Tracking** (`SAM2` / `SigLIP` / small VLM distillation) cho phân tích sự kiện & truy vấn ngôn ngữ tự nhiên trên video | `SA-V`, `LVOS`, `Ref-Youtube-VOS`, `LVIS` | Planned |
| **Project 4** | `bev-3d-perception` *(Planned)* | Multi-Camera 3D Perception & Bird's-Eye-View Tracking trong nhà máy / khu đô thị | `AI City Challenge 3D`, `nuScenes-mini` / keyframes | Backlog |

---

## Nguyên tắc chung cho toàn bộ Workspace

1. **Đo lường định lượng làm gốc:** Mọi cải tiến thuật toán đều phải có **Ablation Study** so sánh với Baseline (`HOTA`, `IDF1`, `MOTA`, `IDSW`, `FPS`, `VRAM`) bằng chuẩn `TrackEval` (kèm MTMC evaluator cho bài toán đa camera).
2. **Không chỉ dừng ở Notebook:** Mỗi dự án phải đi trọn vòng đời từ thuật toán → tối ưu runtime (`ONNX` / `TensorRT`, `uv` ghim `Python 3.12`) → đóng gói dịch vụ (`Native WSL2 GPU Worker` + `Docker CPU Infra`, `FastAPI`, telemetry) → kiểm soát bản quyền (`AGPL-3.0` guardrails sau `BaseDetector`) → tài liệu kiến trúc, `LESSONS.md`, mã lỗi/log chuẩn ([CONVENTIONS.md](./CONVENTIONS.md)) và ADR đầy đủ.
3. **Không tự xây Monolith VMS:** Dùng `MediaMTX` làm tầng VMS Media Plane (ghép `go2rtc` nếu cần stream qua Cloudflare Tunnel) và giữ các repo AI xử lý độc lập theo đặc thù từng bài toán ([ADR-004](https://github.com/nkthienai-lucky/edge-mtmc-tracker/blob/main/docs/adr/ADR-004-vms-backbone-vs-standalone-cv-repos.md), [ADR-005](https://github.com/nkthienai-lucky/edge-mtmc-tracker/blob/main/docs/adr/ADR-005-rust-go-kornia-zerocopy-and-zero-cost-stack.md)).
4. **Chuyển giao domain minh bạch:** Khi áp dụng sang domain thực tế thiếu nhãn GT (như camera đường phố Việt Nam), kết hợp benchmark trên tập GT tương đồng gần nhất + đo **Proxy Metrics** trên video đích thay vì ước lượng cảm tính.
