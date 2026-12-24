# Traceability Matrix — TMS

Ma trận truy vết đầy đủ từ `NEED → FEAT → UC → SUPL` cho 10 issues mẫu trong repository `tms-requirements` (Section 5.3).

| REQ ID | NEED | FEAT | UC | SUPL | Labels chính | Milestone | Kanban Column |
|--------|------|------|----|------|--------------|-----------|---------------|
| #1 | NEED-01 | — | — | — | `feature`, `NEED-01`, `P0-Critical`, `ready-for-dev` | Phase 1 — MVP | Specified |
| #2 | NEED-02 | — | — | — | `feature`, `NEED-02`, `P1-High`, `needs-analysis` | Phase 2 — Enhanced | In Analysis |
| #3 | NEED-01 | FEAT-01 | — | — | `feature`, `NEED-01`, `P0-Critical`, `in-progress` | Phase 1 — MVP | In Development |
| #4 | NEED-01 | FEAT-02 | — | — | `feature`, `NEED-01`, `P1-High`, `ready-for-dev` | Phase 1 — MVP | Specified |
| #5 | NEED-02 | FEAT-03 | — | — | `feature`, `NEED-02`, `P1-High`, `needs-analysis` | Phase 2 — Enhanced | In Analysis |
| #6 | NEED-01 | FEAT-01 | UC-DK-01 | — | `use-case`, `NEED-01`, `P0-Critical`, `in-progress` | Phase 1 — MVP | In Development |
| #7 | NEED-01 | FEAT-01 | UC-DK-02 | — | `use-case`, `NEED-01`, `P1-High`, `ready-for-dev` | Phase 1 — MVP | Specified |
| #8 | NEED-01 | FEAT-01 | UC-DK-03 | — | `use-case`, `NEED-01`, `P2-Medium` | Phase 1 — MVP | In Review |
| #9 | NEED-01 | FEAT-01, FEAT-02 | UC-DK-01 | SUPL-P-01 | `non-functional`, `NEED-01`, `P0-Critical`, `FURPS-P`, `ready-for-dev` | Phase 1 — MVP | Specified |
| #10 | NEED-02 | FEAT-03 | UC-TC-01 | — | `use-case`, `NEED-02`, `P1-High`, `blocked` | Phase 2 — Enhanced | Backlog |

## Kiểm tra độ phủ (Coverage Summary)
- **Tổng số issues:** 10 (`2 NEED`, `3 FEAT`, `4 UC`, `1 SUPL`)
- **UC có liên kết FEAT cha:** 4/4 (100%) — `#6`, `#7`, `#8` → `#3` (`FEAT-01`); `#10` → `#5` (`FEAT-03`).
- **FEAT có liên kết NEED cha:** 3/3 (100%) — `#3`, `#4` → `#1` (`NEED-01`); `#5` → `#2` (`NEED-02`).
- **SUPL có liên kết FEAT & UC:** 1/1 (100%) — `#9` (`SUPL-P-01`) → `#3`, `#4`, `#6`.
- **Issue đang bị chặn (`blocked`):** 1 — `#10` (`UC-TC-01`) chờ dữ liệu chuẩn hóa từ `FEAT-04`.

## Quy ước Cross-Reference
- **Trong Epic FEAT:** Dùng task list `- [ ] #6 UC-DK-01: Đăng ký môn học` — GitHub tự động tick checkbox khi issue `#6` được đóng.
- **Trong Issue UC:** Luôn ghi rõ dòng `- FEAT ID: FEAT-XX (#số_issue)` để workflow `check-traceability.yml` kiểm tra tự động mỗi sáng thứ Hai.
- **Trong Commit message:** `git commit -m "Implement UC-DK-01 validation (closes #6)"`
- **Trong Pull Request description:** `Closes #6` — Khi PR merge vào `main`, workflow `auto-close-issue.yml` (và tính năng native của GitHub) sẽ đóng issue `#6` và Built-in Automation sẽ chuyển thẻ sang `Done`.
