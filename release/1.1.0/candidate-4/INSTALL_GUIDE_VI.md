# Hướng dẫn cài đặt bản thử nghiệm 1.1.0 RC4

Đây là **bản thử nghiệm thứ tư (RC4)** của phiên bản 1.1.0 – chưa phải bản phát hành chính thức trên GitHub Releases.
Bản ổn định mới nhất đã phát hành vẫn là **1.0.5**.

## 1. Kiểm tra file trước khi cài

File: `IELTS_Vocabulary_Master_1.1.0_RC4.apk` (86.392.873 byte).

Trên Windows (PowerShell):

```powershell
Get-FileHash .\IELTS_Vocabulary_Master_1.1.0_RC4.apk -Algorithm SHA256
```

Kết quả phải là:
`5CF4FECBF4823B1C810FB757E7C97B842D623FEEA6F1828C0026A18A73343100`
(giống nội dung `SHA256.txt`). Nếu khác, **không cài** – file đã bị hỏng hoặc bị thay đổi.

## 2. Nâng cấp (giữ nguyên tiến độ học)

Áp dụng cho máy đang có **1.0.0–1.0.5**, **bản thử nghiệm 1.1.0** (versionCode 7), **RC2** (8) hoặc **RC3** (9).
Yêu cầu Android 7.0 trở lên; nên còn trống khoảng 200 MB.

1. (Khuyên dùng) Trong ứng dụng: **Cá nhân → Sao lưu & khôi phục**, tạo bản sao lưu và lưu file ra ngoài.
2. Chép APK vào điện thoại và mở nó. **Không gỡ ứng dụng cũ** – gỡ cài đặt sẽ xóa tiến độ.
3. Nếu Android hỏi, cho phép "Cài ứng dụng không rõ nguồn gốc" cho trình quản lý file/trình duyệt.
4. Chọn **Cập nhật**. RC4 được ký bằng cùng chứng chỉ với tất cả các bản trước nên Android chấp nhận cập nhật.
5. Lần mở đầu tiên sau khi cập nhật, màn hình "Đang chuẩn bị dữ liệu từ vựng và bài học…" hiện khoảng
   **10–25 giây** (nạp 688 bài học). Hãy chờ. Nếu lỡ bấm Quay lại hoặc ứng dụng bị đóng giữa chừng, chỉ cần mở lại:
   ứng dụng tự làm lại bước này, không mất dữ liệu.
6. Từ đã học, lịch ôn, chuỗi ngày học, mục tiêu, câu hỏi đã lưu, cụm từ đã lưu, bài viết nháp và bản ghi âm luyện
   nói được giữ nguyên.

Nếu Android báo xung đột chữ ký: máy đang có một bản ký bằng khóa khác (ví dụ bản debug). Hãy sao lưu dữ liệu, gỡ
bản đó, cài RC4 rồi khôi phục từ file sao lưu.

## 3. Cài mới

Mở APK → Cài đặt → làm theo màn hình giới thiệu (lần đầu cần khoảng 20 giây để chuẩn bị dữ liệu). Không cần tài
khoản, không cần Internet; ứng dụng không có quyền truy cập Internet. Bản ghi âm chỉ lưu trong máy.

## 4. Có gì mới so với RC3

* **Task 2: 128 bài** (+8) về nước (khan hiếm nước, giá nước, cấp nước công hay tư), năng lượng (tiêu thụ điện hộ gia
  đình, từ bỏ nhiên liệu hóa thạch) và mạng xã hội (sức khỏe tinh thần, các mối quan hệ, chia sẻ thông tin cá nhân).
* Sửa nội dung: mở bài Part 2 đa dạng hơn, văn nói tự nhiên hơn, một câu chuyện Part 2 bị trùng ý được viết lại,
  sửa một mô tả sai trên bản đồ Task 1; thêm collocation cho gần 150 từ khóa.
* **Lịch sử luyện nói:** bản ghi âm của câu hỏi đã bị thay trong RC3 giờ hiện đúng câu hỏi gốc, nghe lại và xóa được;
  màn hình lịch sử liệt kê mọi bản ghi âm.
* **Ổn định hơn:** nếu dữ liệu bài học trên máy bị hỏng, ứng dụng tự dựng lại thay vì không mở được.
* Giao diện không còn bị cắt chữ khi đặt cỡ chữ hệ thống lớn.

## 5. Nên thử

* **Luyện tập → Speaking / Writing**: mở bài mới, **Hiện bài mẫu**, chuyển **Tiếng Anh / Tiếng Việt / Song ngữ / Từng câu**.
* Chạm **từ được tô màu** → **Lưu vào từ vựng & flashcard** → ôn trong **Cụm từ đã lưu**.
* **Luyện nói** có ghi âm, rồi mở **Lịch sử luyện nói** để nghe lại / xóa. *Hãy nghe thử bằng tai – điều này chưa
  được kiểm tra trên máy thật.*
* **Luyện viết**: hẹn giờ, đếm từ, menu ⋮ → **Xuất tệp .txt**.
* Bật chế độ máy bay để kiểm tra hoạt động ngoại tuyến.

## 6. Lưu ý

* Bài mẫu do AI hỗ trợ biên soạn để luyện tập, **không phải** tài liệu IELTS chính thức và **chưa được chấm điểm
  chính thức**; chưa có giáo viên IELTS duyệt.
* Đề "dự đoán / gần đây" chỉ mang tính tham khảo, có nguồn và ngày, không đảm bảo xuất hiện trong kỳ thi.
* Bản này mới được kiểm thử trên máy ảo Android 16; chưa thử trên điện thoại thật.
