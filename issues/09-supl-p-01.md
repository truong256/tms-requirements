---
number: 9
title: "[SUPL] SUPL-P-01: Hiệu năng — phản hồi <= 2s với 5.000 CCU"
labels: ["non-functional", "NEED-01", "P0-Critical", "FURPS-P", "ready-for-dev"]
milestone: "Phase 1 — MVP"
kanban_column: "Specified"
---

## Loại SUPL
Performance (`FURPS-P`)

## FEAT liên quan
- FEAT-01 (#3): Đăng ký môn học trực tuyến
- FEAT-02 (#4): Xếp thời khóa biểu tự động

## UC liên quan
- UC-DK-01 (#6): Đăng ký môn học

## Mô tả
Hệ thống phải phản hồi trong ≤ 2 giây với tối đa 5.000 người dùng đồng thời (CCU) trong giờ cao điểm đăng ký môn học.

## Acceptance Criteria
- [ ] Performance test với JMeter: 5.000 CCU, thời gian phản hồi trung bình ≤ 2s, percentile 95 (p95) ≤ 3s.
- [ ] Tỉ lệ lỗi (error rate) trong suốt bài kiểm thử tải < 0,5%.
- [ ] Test được thực hiện trước mỗi đợt đăng ký môn học trên môi trường staging.

## Cách kiểm thử
- Dùng JMeter script `tests/performance/registration-load-test.jmx`.
- Chạy trên môi trường staging với cấu hình tương đương production.
- Lưu báo cáo HTML kết quả kiểm thử đính kèm vào issue trước khi chuyển sang `Done`.
