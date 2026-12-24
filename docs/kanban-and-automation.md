# Thiết lập GitHub Projects (Kanban Board) & Built-in Automation

Tài liệu hướng dẫn thực hiện Bước 6 (mục 5.3.7) và Bước 7.1 (mục 5.3.8a) cho dự án **TMS — Requirement Tracker**.

## 1. Tạo Project Kanban 6 cột

1. Trong repository `tms-requirements`, mở tab **Projects** → nhấn **New project**.
2. Chọn template **Board** (Kanban) → đặt tên: **`TMS — Requirement Tracker`**.
3. Tạo/chỉnh sửa field `Status` thành đúng **6 cột** sau:

| Thứ tự | Tên cột | Ý nghĩa | Điều kiện vào cột (quy ước team) |
|--------|---------|---------|----------------------------------|
| 1 | `Backlog` | Yêu cầu mới ghi nhận hoặc đang bị blocked, chưa ưu tiên sprint hiện tại | Issue mới tạo chưa được BA nhận |
| 2 | `In Analysis` | BA đang phân tích, làm rõ nghiệp vụ và viết Acceptance Criteria | Có label `needs-analysis` và BA assignee |
| 3 | `Specified` | Đã đặc tả đầy đủ, sẵn sàng bàn giao cho developer | Đã có AC, FEAT ID, Priority, label `ready-for-dev` |
| 4 | `In Development` | Developer đang code (có branch/PR liên kết) | Có label `in-progress` và dev assignee |
| 5 | `In Review` | QA đang test hoặc PR đang được code review | Có PR mở hoặc vừa merge lên staging |
| 6 | `Done` | Đã merge, deploy staging/production và QA verify xong | Issue ở trạng thái `Closed` |

## 2. Phân bố 10 issues mẫu trên Kanban Board

| Cột Kanban | Số lượng | Danh sách Issues |
|------------|----------|------------------|
| `Backlog` | 1 | `#10` UC-TC-01 *(đang gắn label `blocked`)* |
| `In Analysis` | 2 | `#2` NEED-02, `#5` FEAT-03 |
| `Specified` | 4 | `#1` NEED-01, `#4` FEAT-02, `#7` UC-DK-02, `#9` SUPL-P-01 |
| `In Development` | 2 | `#3` FEAT-01, `#6` UC-DK-01 |
| `In Review` | 1 | `#8` UC-DK-03 |
| `Done` | 0 | *(chưa có issue đóng ở đầu sprint)* |
| **Tổng** | **10** | **2 NEED, 3 FEAT, 4 UC, 1 SUPL** |

> Gợi ý: Thêm **Custom field** trên GitHub Projects (nếu muốn quản lý trực quan hơn):
> - `Priority` (Single select): `P0-Critical`, `P1-High`, `P2-Medium`, `P3-Low`
> - `NEED` (Single select): `NEED-01`, `NEED-02`, `NEED-03`

## 3. Thêm issues vào board

- **Cách 1 (thủ công):** Trong trang Project, nhấn **+ Add item** ở cuối cột và dán URL từng issue (`#1`–`#10`).
- **Cách 2 (tự động — khuyến nghị):** Cấu hình rule **Auto-add to project** ở mục 4 bên dưới.

## 4. Cấu hình Built-in Automation (tab Workflows của Project)

Mở Project **`TMS — Requirement Tracker`** → nhấn biểu tượng `...` (góc trên bên phải) → chọn **Workflows**, sau đó bật và cấu hình 4 rule sau:

1. **Auto-add to project**
   - **Repository:** `truong256/tms-requirements`
   - **Filter:** `is:issue is:open label:use-case` *(có thể tạo thêm filter cho `label:feature,non-functional,change-request`)*
   - **Action:** Tự động thêm vào board (mặc định vào cột `Backlog`).
2. **Item closed**
   - **Trigger:** Issue được đóng (`closed`).
   - **Action:** Set `Status` → **`Done`**.
3. **Pull request merged**
   - **Trigger:** Pull Request liên kết với issue được merge.
   - **Action:** Set `Status` → **`In Review`** *(lưu ý: nếu dùng `auto-close-issue.yml` sẽ đóng issue ngay sau khi PR merge, vì vậy chọn 1 trong 2: hoặc PR dùng `Refs #6` để chuyển sang `In Review` cho QA verify trước khi đóng, hoặc dùng `Closes #6` để đóng thẳng sang `Done`)*.
4. **Item reopened**
   - **Trigger:** Issue đã đóng bị mở lại (`reopened`).
   - **Action:** Set `Status` → **`In Analysis`**.
