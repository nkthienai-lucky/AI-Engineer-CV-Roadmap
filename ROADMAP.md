# Lộ trình phát triển — AI-Engineer-CV

Lộ trình xây dựng chuỗi dự án Computer Vision theo hướng **Production & Research-ready**, tập trung vào **MOD (Moving/Multi-Object Detection)**, **MOT/MTMC Tracking**, và **Edge AI Deployment** cho bài toán **Smart City / ITS / Sports**.

---

## Tổng quan các dự án

| Giai đoạn | Dự án | Trọng tâm kỹ thuật | Dataset chính | Trạng thái |
|---|---|---|---|---|
| **Project 1** | `edge-mtmc-tracker` | Edge-Cloud MTMC, C-BIoU, NSA Kalman, Lazy Quality Re-ID, Spatio-Temporal Graph, TensorRT FP16/INT8, Anti-False-Alarm | `CityFlow`, `Synthehicle`, `VisDrone-MOT`, `Wildtrack`, `MMPTrack` | **Active (`M0` Docs Complete)** |
| **Project 2** | `smart-traffic-vn` *(Planned)* | Chuyên biệt hóa camera giao thông Việt Nam (xe máy mật độ cao, góc xiên, 10–15 FPS, Perspective-aware tracking, LPR Temporal Voting, đo tốc độ Homography) | `VisDrone-MOT` + tập `Vietnam Traffic` + video thực tế + Proxy Metrics | Planned |
| **Shared Phase** | `cv-edge-sdk` *(Planned after P2)* | Trích xuất thin package dùng chung từ P1 + P2 (`TRT/ONNX BaseDetector`, `C-BIoU + NSA Kalman`, `cv_logging` scrubbing/rate-limit); nối vào VMS chuẩn qua `MediaMTX` | — | Planned after P2 |
| **Project 3** | `football-tactical-track` *(Planned)* | Tracking thể thao phi tuyến trên mặt phẳng sân 2D (Pitch Keypoints Homography, OC-SORT, Team-aware constraint, phát hiện bóng nhỏ) | `SoccerNet-Tracking`, `SportsMOT` | Planned |
| **Project 4** | `bev-3d-perception` *(Planned)* | Multi-Camera 3D Perception & Bird's-Eye-View Tracking trong nhà máy / khu đô thị | `AI City Challenge 3D`, `nuScenes` | Backlog |

---

## Nguyên tắc chung cho toàn bộ Workspace

1. **Đo lường định lượng làm gốc:** Mọi cải tiến thuật toán đều phải có **Ablation Study** so sánh với Baseline (`HOTA`, `IDF1`, `MOTA`, `IDSW`, `FPS`, `VRAM`) bằng chuẩn `TrackEval`.
2. **Không chỉ dừng ở Notebook:** Mỗi dự án phải đi trọn vòng đời từ thuật toán → tối ưu runtime (`ONNX` / `TensorRT`) → đóng gói dịch vụ (`Docker Compose`, `FastAPI`, telemetry) → tài liệu kiến trúc, `LESSONS.md`, mã lỗi/log chuẩn ([CONVENTIONS.md](./CONVENTIONS.md)) và ADR đầy đủ.
3. **Không tự xây Monolith VMS:** Dùng `MediaMTX` làm tầng VMS Media Plane và giữ các repo AI xử lý độc lập theo đặc thù từng bài toán ([ADR-004](./edge-mtmc-tracker/docs/adr/ADR-004-vms-backbone-vs-standalone-cv-repos.md)).
4. **Chuyển giao domain minh bạch:** Khi áp dụng sang domain thực tế thiếu nhãn GT (như camera đường phố Việt Nam), kết hợp benchmark trên tập GT tương đồng gần nhất + đo **Proxy Metrics** trên video đích thay vì ước lượng cảm tính.
