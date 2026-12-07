# AI-Engineer-CV

Không gian làm việc chuyên biệt cho các dự án **Computer Vision, Multi-Object Tracking (MOT), Multi-Target Multi-Camera Tracking (MTMC), Edge AI & Smart City Video Analytics**.

Mỗi thư mục con là một **repository độc lập** (có lịch sử Git, cấu hình môi trường, tài liệu kiến trúc và benchmark riêng), giúp tách biệt hoàn toàn với nhánh hệ thống LLM tại `../AI-Engineer-LLM`.

---

## Danh mục dự án

| Dự án | Trạng thái | Bài toán & Điểm nhấn kỹ thuật | Tài liệu |
|---|---|---|---|
| **[edge-mtmc-tracker](./edge-mtmc-tracker)** | `M0 — Spec & Architecture` | **Edge-Cloud Multi-Camera Multi-Target Tracking (MTMC) & Smart City Analytics**: YOLO11 + Improved SCT (`C-BIoU`, `NSA Kalman`) + Lazy Quality-Aware Re-ID (`OSNet`/`ResNet18-IBN`) + Spatio-Temporal Graph & `k`-Reciprocal Re-ranking + TensorRT/ONNX Edge Simulation + Track-based Anti-False-Alarm Rules | [README](./edge-mtmc-tracker/README.md) · [STATUS](./edge-mtmc-tracker/STATUS.md) · [LESSONS](./edge-mtmc-tracker/LESSONS.md) · [PRD](./edge-mtmc-tracker/docs/01-PRD-AND-SCOPE.md) · [Error/Runbooks](./edge-mtmc-tracker/docs/09-ERROR-CONVENTIONS-LOGGING-AND-RUNBOOKS.md) |

> Xem lộ trình tổng thể các dự án CV tiếp theo tại [ROADMAP.md](./ROADMAP.md) và quy chuẩn chung toàn workspace (Mã lỗi, Log, VMS Policy) tại [CONVENTIONS.md](./CONVENTIONS.md).

---

## Môi trường phát triển & Baseline phần cứng

| Thành phần | Thông số cục bộ đã xác nhận | Ghi chú triển khai CV / Edge |
|---|---|---|
| **GPU** | `NVIDIA GeForce RTX 5060` (`8,151 MiB` VRAM, Blackwell `sm_120`) | Dùng để train/fine-tune YOLO11, build TensorRT `FP16`/`INT8` engine và mô phỏng đa luồng Edge-Cloud |
| **CPU / RAM** | `Intel(R) Core(TM) i7-10700` (16 threads), `23 GiB` RAM | Đủ chạy 3–4 container Edge Node song song + Central Aggregator + Redis/FastAPI |
| **Toolchain** | `Docker`, `Python 3.14.4`, `uv` | Tách môi trường bằng `uv` hoặc Docker CUDA image tương thích Blackwell (`sm_120`) |

---

## Quy ước tổ chức & Git Submodule

- Hiện tại, các dự án con (như `edge-mtmc-tracker/`) được khởi tạo làm **standalone git repo** và được liệt kê trong `.gitignore` của repo cha để tránh tạo `gitlink` cục bộ chưa có remote URL.
- Khi đẩy các repo lên GitHub, có thể chuyển sang quản lý qua Git Submodules nếu muốn:

```bash
# Ví dụ sau khi tạo remote cho edge-mtmc-tracker
git submodule add git@github.com:<username>/edge-mtmc-tracker.git edge-mtmc-tracker
```
