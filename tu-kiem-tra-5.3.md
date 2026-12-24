# Tự kiểm tra — Section 5.3 (Quản lý yêu cầu với GitHub Issues & Projects)

> Trả lời đầy đủ 5 câu hỏi tại trang 26 giáo trình Chương 5 — AMS331.

---

## Câu 1
> Sau khi hoàn thành thực hành, chụp màn hình Kanban board của bạn và giải thích: (a) có bao nhiêu issue trong mỗi cột? (b) issue nào đang bị blocked? (c) làm sao để biết issue nào đã sẵn sàng cho developer?

*(Khi nộp bài thực tế trên GitHub, đính kèm ảnh chụp màn hình Project **`TMS — Requirement Tracker`**.)*

Dựa trên cấu hình 10 issues mẫu trong `5.3/issues/` và tài liệu [kanban-and-automation.md](docs/kanban-and-automation.md):

**(a) Số lượng issue trong mỗi cột (6 cột):**
| Cột | Số lượng | Danh sách issue |
|-----|----------|-----------------|
| `Backlog` | 1 | `#10` (`UC-TC-01`) |
| `In Analysis` | 2 | `#2` (`NEED-02`), `#5` (`FEAT-03`) |
| `Specified` | 4 | `#1` (`NEED-01`), `#4` (`FEAT-02`), `#7` (`UC-DK-02`), `#9` (`SUPL-P-01`) |
| `In Development` | 2 | `#3` (`FEAT-01`), `#6` (`UC-DK-01`) |
| `In Review` | 1 | `#8` (`UC-DK-03`) |
| `Done` | 0 | *(chưa có issue đóng ở thời điểm khởi tạo sprint)* |

**(b) Issue đang bị `blocked`:**
- **`#10` — `[UC] UC-TC-01: Tra cứu chương trình đào tạo`** (nằm ở cột `Backlog`, mang label màu đỏ `blocked`). Nguyên nhân: đang chờ dữ liệu danh mục môn học và khung CTĐT chuẩn hóa từ `FEAT-04`.

**(c) Cách nhận biết issue đã sẵn sàng cho developer:**
- Nhìn vào cột **`Specified`** trên Kanban board — đây là các yêu cầu đã được BA phân tích xong.
- Lọc nhanh bằng bộ lọc GitHub: `is:issue is:open label:ready-for-dev -label:blocked`.
- Kiểm tra nội dung issue đã có đầy đủ: `FEAT ID`, `Acceptance Criteria` dạng checkbox, `Main Flow`/`Exception Flows` và mức ưu tiên (`P0-Critical` → `P3-Low`). Trong tập mẫu, các issue sẵn sàng cho dev là `#1`, `#4`, `#7`, `#9` (trực tiếp lập trình/kiểm thử tải: `#7 UC-DK-02` và `#9 SUPL-P-01`).

---

## Câu 2
> So sánh Issue Template và GitHub Actions trong việc duy trì chất lượng yêu cầu. Issue template giải quyết vấn đề gì? GitHub Actions giải quyết vấn đề gì? Có thể dùng một trong hai mà không cần cái kia không?

| Tiêu chí | Issue Template | GitHub Actions |
|----------|----------------|----------------|
| **Thời điểm tác động** | **Trước/khi** người dùng tạo issue (phòng ngừa - proactive) | **Sau khi** sự kiện xảy ra như tạo issue, mở/merge PR, hoặc theo lịch cron (kiểm tra & tự động hóa - reactive/scheduled) |
| **Vấn đề giải quyết** | Chuẩn hóa cấu trúc và nội dung yêu cầu (User Story, Acceptance Criteria, Impact Analysis, Steps to Reproduce), giảm thiếu sót thông tin ngay từ đầu. | Tự động hóa thao tác lặp lại (gán label, đóng issue khi merge PR) và phát hiện sai sót/GAP (cảnh báo UC không có `FEAT ID`). |
| **Mức độ ràng buộc** | Hướng dẫn định dạng; người dùng vẫn có thể xóa hoặc bỏ trống trường bắt buộc nếu không dùng Issue Forms. | Có thể kiểm tra bằng logic/regex và cảnh báo hoặc thất bại job tự động mà không phụ thuộc ý thức cá nhân. |

**Có thể dùng một trong hai mà không cần cái kia không?**
- Có thể dùng riêng trong dự án rất nhỏ (< 20–30 yêu cầu): chỉ dùng Issue Template để chuẩn hóa cách viết, còn việc gán nhãn và rà soát liên kết làm thủ công.
- Tuy nhiên, trong dự án cỡ vừa như TMS (12 người, 50–80 UC), **nên kết hợp cả hai**: Template giúp *đầu vào sạch và đồng nhất*, còn GitHub Actions giúp *duy trì kỷ luật và phát hiện GAP liên tục* mà không tốn công BA kiểm tra thủ công từng issue.

---

## Câu 3
> Một đồng nghiệp tạo issue UC mới nhưng quên không liên kết đến FEAT cha và không gán label. Hệ thống GitHub của bạn sẽ phát hiện việc này như thế nào?

Hệ thống kết hợp **3 lớp kiểm soát** (Built-in Automation + GitHub Actions + quy trình thủ công):

1. **Lớp 1 — GitHub Actions tự động gán label (ngay khi mở issue):**
   - `label-issue.yml` kích hoạt bởi `issues: [opened]`, nhận diện tiền tố `[UC]` trong tiêu đề để tự gắn label `use-case` (và `NEED-XX` nếu có nhắc đến trong nội dung).
   - `auto-needs-analysis.yml` tự gắn thêm `needs-analysis` (vì đây không phải `bug`).
   - Đồng thời, nhờ `config.yml` đặt `blank_issues_enabled: false`, đồng nghiệp bắt buộc phải chọn template nên giảm tối đa khả năng bỏ sót cả cấu trúc lẫn label.
2. **Lớp 2 — Built-in Automation của GitHub Projects:**
   - Rule **Auto-add to project** thấy issue vừa có label `use-case` sẽ tự động đưa issue vào cột **`Backlog`** trên board `TMS — Requirement Tracker`, tránh bị "rơi rớt" ngoài bảng theo dõi.
3. **Lớp 3 — GitHub Actions kiểm tra traceability (`check-traceability.yml`) & quy trình review thủ công:**
   - Workflow `check-traceability.yml` chạy định kỳ 9h sáng thứ Hai (hoặc chạy tay qua `workflow_dispatch`), quét toàn bộ issue có label `use-case` và tìm những issue không khớp biểu thức `FEAT ID:\s*.*FEAT-[0-9]+`. Issue UC thiếu liên kết sẽ bị in ra log và gắn cảnh báo `::warning::`.
   - Khi BA họp backlog refinement/sprint planning, BA kiểm tra danh sách cảnh báo (và cột `Backlog` trên Kanban), bổ sung `FEAT ID` vào issue UC và thêm dòng `- [ ] #...` vào task list của FEAT cha trước khi chuyển sang `Specified`.

---

## Câu 4
> Thiết kế một GitHub Actions workflow tự động gán label `needs-analysis` cho tất cả issue mới tạo **trừ** các issue có label `bug` (vì bug cần fix ngay, không cần phân tích). Viết file YAML hoàn chỉnh.

File thực tế đã được lưu tại [.github/workflows/auto-needs-analysis.yml](.github/workflows/auto-needs-analysis.yml):

```yaml
name: Auto-label needs-analysis (exclude bugs)

on:
  issues:
    types: [opened]

permissions:
  issues: write

jobs:
  add-needs-analysis:
    runs-on: ubuntu-latest
    steps:
      - name: Check bug label and apply needs-analysis
        uses: actions/github-script@v7
        with:
          github-token: ${{ secrets.GITHUB_TOKEN }}
          script: |
            const issue = context.payload.issue;
            const labelNames = (issue.labels || []).map(l => l.name.toLowerCase());
            const isBug = labelNames.includes('bug') || /^\[BUG\]/i.test((issue.title || '').trim());

            if (isBug) {
              console.log(`Issue #${issue.number} là bug — bỏ qua việc gán label needs-analysis.`);
              return;
            }

            if (labelNames.includes('needs-analysis')) {
              console.log(`Issue #${issue.number} đã có sẵn label needs-analysis.`);
              return;
            }

            await github.rest.issues.addLabels({
              owner: context.repo.owner,
              repo: context.repo.repo,
              issue_number: issue.number,
              labels: ['needs-analysis']
            });
            console.log(`Đã gán label needs-analysis cho issue #${issue.number}.`);
```

> Lưu ý: Workflow kiểm tra đồng thời `labelNames.includes('bug')` và tiền tố tiêu đề `[BUG]` để tránh trường hợp người tạo quên gắn nhãn bug hoặc thứ tự chạy giữa các workflow làm gán nhầm `needs-analysis`.

---

## Câu 5
> Với quy mô 12 người và 80 UC như TMS, GitHub Issues & Projects có thực sự đáp ứng được không? Những hạn chế nào của GitHub sẽ trở nên rõ rệt nhất khi dự án phát triển? Bạn sẽ giải quyết những hạn chế đó như thế nào?

**Đánh giá khả năng đáp ứng:**
GitHub Issues & Projects **đáp ứng được ở mức khá tốt** cho TMS nếu team ưu tiên tiết kiệm chi phí (miễn phí cho cả 12 thành viên và private repo) và đã quen làm việc với Git/PR. Tuy nhiên, ở ngưỡng **80 UC + 30–50 SUPL (tổng > 110–130 issues)**, các giới hạn của GitHub sẽ bộc lộ khá rõ.

**Những hạn chế rõ rệt nhất khi dự án phát triển:**
1. **Thiếu Workflow Engine thật sự:** Không có Conditions/Validators để chặn thành viên kéo thẳng issue từ `Backlog` sang `Done` khi chưa có `Acceptance Criteria` hoặc chưa QA verify.
2. **Quản lý thuộc tính RE bằng Labels dễ lộn xộn:** Khi số lượng label tăng (loại, NEED, ưu tiên, trạng thái, FURPS+), giao diện trở nên rối và khó đảm bảo mỗi issue chỉ có duy nhất 1 label ưu tiên/trạng thái.
3. **Traceability thủ công và khó truy vấn sâu:** Không có ngôn ngữ truy vấn mạnh như JQL để phát hiện nhanh các tổ hợp GAP phức tạp (vd: UC `Must-have` bị `blocked` > 5 ngày hoặc FEAT chưa có UC con).
4. **Báo cáo & Dashboard hạn chế:** Không có sẵn Burndown/Velocity/Cumulative Flow Diagram hay lịch gửi email tự động cho Trưởng phòng Đào tạo/PO.

**Cách khắc phục nếu tiếp tục dùng GitHub:**
- Dùng **GitHub Issue Forms** (YAML) với `validations: required: true` để bắt buộc nhập `FEAT ID`, `Acceptance Criteria`, `Kano`, `MoSCoW`.
- Kết hợp **GitHub Projects v2 custom fields** (`Priority`, `NEED`, `MoSCoW`, `Sprint/Iteration`) thay vì lạm dụng labels.
- Viết **GitHub Actions** kiểm tra traceability (`check-traceability.yml`), kiểm tra AC trước khi cho phép đổi sang `ready-for-dev`, và xuất báo cáo định kỳ sang **Notion/Wiki**.
- Khi dự án vượt mốc ~100–150 yêu cầu hoặc cần audit/compliance/báo cáo quản trị chuyên sâu, cân nhắc chuyển sang **Jira** (hoặc tích hợp Jira + GitHub).
