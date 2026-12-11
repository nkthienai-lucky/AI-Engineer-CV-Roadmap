# Lộ trình phát triển — AI-Engineer-CV

Lộ trình xây dựng chuỗi dự án Computer Vision theo hướng **Production & Research-ready**, tập trung vào **MOD (Moving/Multi-Object Detection)**, **MOT/MTMC Tracking**, và **Edge AI Deployment** cho bài toán **Smart City / ITS / Sports**.

---

## Tổng quan các dự án

| Giai đoạn | Dự án | Trọng tâm kỹ thuật | Dataset chính | Trạng thái |
|---|---|---|---|---|
| **Project 1** | [`edge-mtmc-tracker`](https://github.com/nkthienai-lucky/edge-mtmc-tracker) | Edge-Cloud MTMC (Full v1 + v2: Native Batched `FFmpeg NVDEC + TRT 10.16 FP16`, `MediaMTX` + `go2rtc` UI, `C-BIoU + NSA Kalman + CMC + MOG2` trong `crates/sct-rs` `PyO3`, Lazy Re-ID `512-dim f16` + `EdgeCropServer`, `NATS JetStream`, CPU `Central` + `Qdrant` + `SQLite WAL`, 4 Rules + `DualRateMOD`, `DecisionVerifier` + `global_id.merged`, `CloudSyncBridge` HMAC-SHA256 + `GrafanaOtlpExporter`, `$0/tháng` Cloudflare Control Plane Workers/D1/Vectorize + `cloudflared` Tunnel) | `VisDrone-MOT` (SCT), `Synthehicle`, `CityFlow`, `Wildtrack` | **M7 (`v2` Phase B — Full v1 + v2) Complete (`M0–M7` Done — M4 Soak `29.50 FPS/stream`; M5 `100%` FA Reduction; M6 Rust SCT `28.90x`, `max_diff 9.09e-13`, `B=4` `35.48 FPS/stream`; M7 Live Cloud `https://edge-mtmc-cloud.khackho01125.workers.dev`; `18` Rust + `412` unit + `17` Worker + `7/7` E2E PASS)** |
| **Project 2** | [`smart-traffic-vn`](https://github.com/nkthienai-lucky/smart-traffic-vn) | All-Nano Edge Vietnamese Traffic Analytics, LPR & Multi-Camera Re-ID (`YOLO11n_vn_v3` `2.61M`, 4-Corner `YOLO11n-pose` LPD `LpD/LpV` + `NanoPlateCRNN` + `AsyncLprWorker`, Perspective-Aware `C-BIoU + NSA Kalman + OC-SORT/ORU` trong `crates/tracker-rs` `PyO3`, Homography Speed + Anti-FA FSM, Dual Edge Runtime `NVDEC + TRT 10.16 FP16` Dynamic `B=4` & `OpenVINO 384×640`, All-Nano Re-ID `OSNetAinDualPart` `1.16M` + Rust SIMD `PyRustVectorGallery` + LPR-Fused MTMC & Clone-Guard) | Drive `VID_2107` & `VID_1908`, Kaggle `duydieunguyen/licenseplates`, `wirqhuy/vietnamese-license-plate-ocr` + `VisDrone2019-MOT` + `Synthehicle` | **M0–M10 Complete (`M0–M10` Done — VN Silver Val `mAP50=0.6220`, VisDrone `HOTA=38.30%`, `4-Stream B=4` `99.22 agg FPS`, CPU `OpenVINO` `165.06 FPS`, Rust Gallery `20.35×`, Synthehicle Offline `IDF1=0.4487 / HOTA=0.3707` & Online `IDF1=0.3708 / HOTA=0.3348`, VN LPR-Fused Recall `0.9722` & `0/5` clone merges; `119` unit + `6` integration PASS)** |
| **Shared Phase** | [`cv-edge-sdk`](https://github.com/nkthienai-lucky/cv-edge-sdk) | Trích xuất thin Python + optional Rust `PyO3` SDK dùng chung từ P1 + P2 (`observability`/`ErrorRegistry`, `TensorRunner` ONNX/TRT/OpenVINO, `FFmpegNvdecSource` + `MotionGate`, `UnifiedTracker` `C-BIoU + NSA + CMC + Perspective + OC-SORT/ORU` + SIMD `VectorGallery`, `CV_MODEL_004` Precision Gate, `SQLiteWalConnection`); nối vào VMS chuẩn qua `MediaMTX` | — | **M0 Complete + M1 Spec Ready (Audited)** |
| **Project 3** | `open-vocab-video-analytics` *(Planned)* | **Multimodal VLM + Open-Vocabulary Grounding & Video Mask Tracking** (`SAM2` / `SigLIP` / small VLM distillation) cho phân tích sự kiện & truy vấn ngôn ngữ tự nhiên trên video | `SA-V`, `LVOS`, `Ref-Youtube-VOS`, `LVIS` | Planned |
| **Project 4** | `bev-3d-perception` *(Planned)* | Multi-Camera 3D Perception & Bird's-Eye-View Tracking trong nhà máy / khu đô thị | `AI City Challenge 3D`, `nuScenes-mini` / keyframes | Backlog |

---

## Nguyên tắc chung cho toàn bộ Workspace

1. **Đo lường định lượng làm gốc:** Mọi cải tiến thuật toán đều phải có **Ablation Study** so sánh với Baseline (`HOTA`, `IDF1`, `MOTA`, `IDSW`, `FPS`, `VRAM`) bằng chuẩn `TrackEval` (kèm MTMC evaluator cho bài toán đa camera).
2. **Không chỉ dừng ở Notebook:** Mỗi dự án phải đi trọn vòng đời từ thuật toán → tối ưu runtime (`ONNX` / `TensorRT`, `uv` ghim `Python 3.12`) → đóng gói dịch vụ (`Native WSL2 GPU Worker` + `Docker CPU Infra`, `FastAPI`, telemetry) → kiểm soát bản quyền (`AGPL-3.0` guardrails sau `BaseDetector`) → tài liệu kiến trúc, `LESSONS.md`, mã lỗi/log chuẩn ([CONVENTIONS.md](./CONVENTIONS.md)) và ADR đầy đủ.
3. **Không tự xây Monolith VMS:** Dùng `MediaMTX` làm tầng VMS Media Plane (ghép `go2rtc` nếu cần stream qua Cloudflare Tunnel) và giữ các repo AI xử lý độc lập theo đặc thù từng bài toán ([ADR-004](https://github.com/nkthienai-lucky/edge-mtmc-tracker/blob/main/docs/adr/ADR-004-vms-backbone-vs-standalone-cv-repos.md), [ADR-005](https://github.com/nkthienai-lucky/edge-mtmc-tracker/blob/main/docs/adr/ADR-005-rust-go-kornia-zerocopy-and-zero-cost-stack.md)).
4. **Chuyển giao domain minh bạch:** Khi áp dụng sang domain thực tế thiếu nhãn GT (như camera đường phố Việt Nam), kết hợp benchmark trên tập GT tương đồng gần nhất + đo **Proxy Metrics** trên video đích thay vì ước lượng cảm tính.
