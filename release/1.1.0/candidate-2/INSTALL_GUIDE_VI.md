# Hướng dẫn cài đặt bản thử nghiệm 1.1.0 RC2

Đây là **bản thử nghiệm thứ hai (RC2)** của phiên bản 1.1.0 – chưa phải bản phát hành chính thức trên GitHub Releases.

## 1. Kiểm tra file trước khi cài

File: `IELTS_Vocabulary_Master_1.1.0_RC2.apk` (85.987.593 byte).

Trên Windows (PowerShell):

```powershell
Get-FileHash .\IELTS_Vocabulary_Master_1.1.0_RC2.apk -Algorithm SHA256
```

Kết quả phải là:
`8E8200AC4BE4548FCAE93BF727FC4465529C1988AC098E9FD02E82541D92E609`
(giống nội dung `SHA256.txt`). Nếu khác, **không cài** – file đã bị hỏng hoặc bị thay đổi.

## 2. Nâng cấp (giữ nguyên tiến độ học)

Áp dụng cho máy đang có **1.0.0–1.0.5** hoặc **bản thử nghiệm 1.1.0 trước đó** (versionCode 7).

1. (Khuyên dùng) Trong ứng dụng: **Cài đặt → Sao lưu dữ liệu**, rồi lưu file sao lưu ra ngoài.
2. Chép APK vào điện thoại và mở nó. **Không gỡ ứng dụng cũ** – gỡ cài đặt sẽ xóa tiến độ.
3. Nếu Android hỏi, cho phép "Cài ứng dụng không rõ nguồn gốc" cho trình quản lý file/trình duyệt.
4. Chọn **Cập nhật**. RC2 được ký bằng cùng chứng chỉ với 1.0.0–1.0.5 và bản thử nghiệm 1.1.0, nên Android chấp
   nhận cập nhật.
5. Lần mở đầu tiên sau khi cập nhật, màn hình "Đang chuẩn bị dữ liệu từ vựng và bài học…" hiện khoảng **10–20 giây**
   (ứng dụng nạp 565 bài học vào máy). Hãy chờ. Nếu lỡ bấm Quay lại, chỉ cần mở lại ứng dụng: bản RC2 tự làm lại
   bước này, không mất dữ liệu.
6. Từ đã học, lịch ôn, chuỗi ngày học, mục tiêu, câu hỏi đã lưu và cụm từ đã lưu được giữ nguyên.

Nếu Android báo "Ứng dụng chưa được cài đặt" hoặc xung đột chữ ký: máy đang có một bản ký bằng khóa khác (ví dụ
bản debug). Hãy sao lưu dữ liệu, gỡ bản đó, cài RC2 rồi khôi phục từ file sao lưu.

## 3. Cài mới

Mở APK → Cài đặt → làm theo màn hình giới thiệu. Không cần tài khoản, không cần Internet. Ứng dụng không có
quyền truy cập Internet. Bản ghi âm luyện nói chỉ lưu trong máy.

## 4. Có gì mới so với bản thử nghiệm trước

* Nhiều bài hơn: Speaking Part 1 **250**, Part 2 **56**, Part 3 **150**; Writing Task 1 **42**, Task 2 **67**.
* Sửa lỗi: ứng dụng có thể đứng mãi ở màn hình "Đang chuẩn bị dữ liệu…" nếu bị đóng giữa lúc nạp bài học lần đầu.
* Lần mở đầu sau cập nhật nhanh hơn (khoảng 2 lần trên máy ảo).
* Ô "Cụm từ đã lưu" trong Speaking hiển thị số cụm đến hạn ôn đúng với các cụm lưu từ bài Speaking.

## 5. Nên thử

* **Luyện tập → Speaking / Writing**: mở vài bài mới, bấm **Hiện bài mẫu**, chuyển **Tiếng Anh / Tiếng Việt / Song ngữ**.
* Chạm vào **từ được tô màu** → **Lưu vào từ vựng & flashcard**, sau đó ôn trong **Cụm từ đã lưu**.
* Task 1: xem biểu đồ, **Dạng bảng**, **Phóng to**.
* Bật chế độ máy bay để kiểm tra ứng dụng hoạt động hoàn toàn ngoại tuyến.

## 6. Lưu ý

* Bài mẫu do AI viết để luyện tập, **không phải** tài liệu IELTS chính thức và **chưa được chấm điểm chính thức**.
  Chưa có giáo viên IELTS duyệt nội dung.
* Đề "dự đoán / gần đây" chỉ mang tính tham khảo, có ghi nguồn và ngày, không phải đề thi chính thức.
* Bản này mới được kiểm thử trên máy ảo Android 16; chưa thử trên điện thoại thật.
