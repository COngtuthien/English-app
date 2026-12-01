# Hướng dẫn cài đặt bản thử nghiệm 1.1.0

Đây là **bản thử nghiệm** (testing) – chưa phải bản phát hành chính thức trên GitHub Releases.

## 1. Kiểm tra file trước khi cài

File: `IELTS_Vocabulary_Master_1.1.0_testing.apk` (85.411.005 byte).

Trên Windows (PowerShell):

```powershell
Get-FileHash .\IELTS_Vocabulary_Master_1.1.0_testing.apk -Algorithm SHA256
```

Kết quả phải là:
`C0D51C4B30458613701B53AE12ABF88A5BA55E145B7DD913F55577478BE885ED`
(giống nội dung `SHA256.txt`). Nếu khác, **không cài** – file đã bị hỏng hoặc bị thay đổi.

## 2. Nâng cấp từ 1.0.x (giữ nguyên tiến độ học)

1. (Khuyên dùng) Trong ứng dụng cũ: **Cài đặt → Sao lưu dữ liệu** và lưu file sao lưu ra ngoài.
2. Chép APK vào điện thoại và mở nó. **Không gỡ ứng dụng cũ** – gỡ cài đặt sẽ xóa tiến độ.
3. Nếu Android hỏi, cho phép "Cài ứng dụng không rõ nguồn gốc" cho trình quản lý file/trình duyệt.
4. Chọn **Cập nhật**. Bản 1.1.0 được ký bằng cùng chứng chỉ với 1.0.0–1.0.5 nên Android chấp nhận cập nhật.
5. Lần mở đầu tiên, ứng dụng chuẩn bị dữ liệu bài học (vài giây) và tự tạo bản sao an toàn
   `user_backup_v1.db` trước khi nâng cấp cơ sở dữ liệu. Từ đã học, lịch ôn, chuỗi ngày học được giữ nguyên.

Nếu Android báo "Ứng dụng chưa được cài đặt" / xung đột chữ ký: bạn đang có một bản được ký bằng khóa khác
(ví dụ bản debug). Hãy sao lưu dữ liệu, gỡ bản đó, cài bản này rồi khôi phục từ file sao lưu.

## 3. Cài mới

Mở APK → Cài đặt → làm theo màn hình giới thiệu. Không cần tài khoản, không cần Internet.

## 4. Tính năng mới cần thử

* **Luyện tập → Speaking**: Part 1 / Part 2 (cue card) / Part 3, chủ đề, xu hướng đề, cụm từ đã lưu.
* **Luyện tập → Writing**: Task 1 (biểu đồ, bảng, quy trình, bản đồ), Task 2, trình soạn thảo có đồng hồ,
  đếm từ, tự lưu nháp, xuất .txt.
* Chạm vào **từ được tô màu** trong bài mẫu để xem nghĩa, ví dụ, collocation và **Lưu** vào ôn tập.
* Nút **EN / VI / Song ngữ / Từng câu** để đổi cách hiển thị bài mẫu.
* **Luyện nói**: lần đầu bấm "Bắt đầu nói", Android sẽ xin quyền **micro**. Bản ghi âm **chỉ lưu trên máy**,
  không bao giờ được tải lên; có thể nghe lại và xóa. Ứng dụng **không chấm điểm** phát âm.

## 5. Quyền ứng dụng

Thông báo nhắc học, khởi động lại nhắc nhở sau khi bật máy, rung, và **ghi âm (mới)**. Ứng dụng **không có quyền
Internet**.

## 6. Lưu ý

* Nội dung bài học do AI (Claude) viết và tự kiểm tra, **chưa được giáo viên/chuyên gia duyệt**. Đề dự đoán
  không phải đề chính thức và không đảm bảo sẽ ra thi.
* Số bài hiện có: Part 1 204, Part 2 27, Part 3 29, Task 1 16, Task 2 13 (chưa đạt mục tiêu ban đầu).
* Báo lỗi: ghi lại màn hình, các bước thực hiện và gửi cho người phát triển.
