# TMS - Hệ thống Quản lý Đào tạo (ICTU)

## Thông tin dự án
- **Môn học:** Phân tích và Quản lý Yêu cầu (AMS331)
- **Thời gian:** 12 tháng
- **Team:** 12 người (3 BA, 5 Dev, 2 QA, 1 PO, 1 RE Lead)
- **Mô hình:** Hybrid (upfront planning + Agile/Scrum)

## Cấu trúc quản lý yêu cầu

### Phân cấp yêu cầu
- **NEED** → Milestone + Issue Epic (`[NEED]`) đại diện cho mục tiêu nghiệp vụ lớn (vd: `NEED-01`: Tự động hóa đăng ký môn học)
- **FEAT** → Label `feature` + Epic issue (`[FEAT]`) chứa task list liên kết tới các UC con
- **UC** → Issue với label `use-case` (`[UC]`) mô tả theo cấu trúc User Story + Acceptance Criteria + Flows
- **SUPL** → Issue với label `non-functional` (`[SUPL]`) + label `FURPS-*` tương ứng
- **Change Request** → Issue với label `change-request` (`[CR]`) phục vụ quy trình kiểm soát thay đổi (CCB)

### Trạng thái yêu cầu
| Cột Projects | Ý nghĩa |
|--------------|---------|
| Backlog | Chưa được ưu tiên cho sprint hiện tại |
| In Analysis | BA đang phân tích |
| Specified | Đã có acceptance criteria |
| In Development | Developer đang code |
| In Review | QA đang test |
| Done | Đã hoàn thành, đã merge |

### Traceability
- Mỗi UC issue chứa tham chiếu đến FEAT cha (`FEAT ID: FEAT-XX (#số_issue)`).
- Mỗi Epic FEAT chứa task list (`- [ ] #...`) liên kết đến các UC con tương ứng.
- Mỗi PR (Pull Request) phải mention ít nhất 1 issue (vd: `Closes #6`).

### Liên kết nhanh
- [Kanban Board](https://github.com/truong256/tms-requirements/projects/1)
- [Issue Templates](https://github.com/truong256/tms-requirements/issues/new/choose)
- [Traceability Matrix](https://github.com/truong256/tms-requirements/wiki/Traceability)

> Repository: `https://github.com/truong256/tms-requirements`

---

## Hướng dẫn sử dụng thư mục `5.3`

Thư mục này chứa đầy đủ cấu hình, templates, GitHub Actions workflows, 10 issues mẫu của dự án TMS, ma trận truy vết, tài liệu Kanban/Automation, script khởi tạo tự động và bài trả lời Tự kiểm tra 5.3.

### Cấu trúc thư mục
```text
5.3/
├── README.md                              # Trang chủ dự án (mục 5.3.2)
├── .github/
│   ├── ISSUE_TEMPLATE/
│   │   ├── feature-request.md             # Template FEAT
│   │   ├── user-story.md                  # Template UC
│   │   ├── bug-report.md                  # Template Bug
│   │   ├── change-request.md              # Template Change Request
│   │   └── config.yml                     # Cấu hình trang New Issue
│   └── workflows/
│       ├── label-issue.yml                # Tự động gán nhãn loại & NEED
│       ├── auto-close-issue.yml           # Tự động đóng issue khi PR merge
│       ├── check-traceability.yml         # Kiểm tra UC mồ côi hàng tuần
│       └── auto-needs-analysis.yml        # Tự gán needs-analysis (trừ bug)
├── config/
│   ├── labels.json                        # 21 labels chuẩn (Bảng 5.5)
│   └── milestones.json                    # 3 milestones theo phase (Bảng 5.6)
├── issues/                                # 10 issues mẫu (#1–#10) cho TMS
│   ├── 01-need-01.md
│   ├── 02-need-02.md
│   ├── 03-feat-01.md
│   ├── 04-feat-02.md
│   ├── 05-feat-03.md
│   ├── 06-uc-dk-01.md
│   ├── 07-uc-dk-02.md
│   ├── 08-uc-dk-03.md
│   ├── 09-supl-p-01.md
│   └── 10-uc-tc-01.md
├── wiki/
│   └── Traceability.md                    # Ma trận truy vết đầy đủ
├── docs/
│   └── kanban-and-automation.md           # Hướng dẫn thiết lập Project Kanban & Built-in Automation
├── scripts/
│   └── setup-github.ps1                   # Script PowerShell đẩy labels/milestones/issues qua GitHub CLI
└── tu-kiem-tra-5.3.md                     # Đáp án 5 câu hỏi Tự kiểm tra 5.3
```

### Khởi tạo nhanh bằng GitHub CLI
1. Tạo repository rỗng `tms-requirements` trên GitHub và đẩy nội dung `.github/` + `README.md` lên nhánh `main`.
2. Cài đặt và đăng nhập GitHub CLI: `gh auth login`.
3. Chạy thử (không tạo dữ liệu thật):
   ```powershell
   .\scripts\setup-github.ps1 -Repo "truong256/tms-requirements" -DryRun
   ```
4. Chạy thật để tạo 21 labels, 3 milestones và 10 issues (`#1`–`#10`):
   ```powershell
   .\scripts\setup-github.ps1 -Repo "truong256/tms-requirements"
   ```
5. Tạo GitHub Project Kanban 6 cột và bật Built-in Automation theo hướng dẫn tại [kanban-and-automation.md](docs/kanban-and-automation.md).
