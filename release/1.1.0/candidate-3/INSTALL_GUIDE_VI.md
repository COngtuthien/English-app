# Hướng dẫn cài đặt bản thử nghiệm 1.1.0 RC3

Đây là **bản thử nghiệm thứ ba (RC3)** của phiên bản 1.1.0 – chưa phải bản phát hành chính thức trên GitHub Releases.

## 1. Kiểm tra file trước khi cài

File: `IELTS_Vocabulary_Master_1.1.0_RC3.apk` (86.328.029 byte).

Trên Windows (PowerShell):

```powershell
Get-FileHash .\IELTS_Vocabulary_Master_1.1.0_RC3.apk -Algorithm SHA256
```

Kết quả phải là:
`247FFE620CFB66FB3380C715A35BF73E0041241DC57A1EB3C84FB687241CC494`
(giống nội dung `SHA256.txt`). Nếu khác, **không cài** – file đã bị hỏng hoặc bị thay đổi.

## 2. Nâng cấp (giữ nguyên tiến độ học)

Áp dụng cho máy đang có **1.0.0–1.0.5**, **bản thử nghiệm 1.1.0** (versionCode 7) hoặc **RC2** (versionCode 8).

1. (Khuyên dùng) Trong ứng dụng: **Cài đặt → Sao lưu dữ liệu**, rồi lưu file sao lưu ra ngoài.
2. Chép APK vào điện thoại và mở nó. **Không gỡ ứng dụng cũ** – gỡ cài đặt sẽ xóa tiến độ.
3. Nếu Android hỏi, cho phép "Cài ứng dụng không rõ nguồn gốc" cho trình quản lý file/trình duyệt.
4. Chọn **Cập nhật**. RC3 được ký bằng cùng chứng chỉ với 1.0.0–1.0.5, bản thử nghiệm 1.1.0 và RC2, nên Android chấp
   nhận cập nhật.
5. Lần mở đầu tiên sau khi cập nhật, màn hình "Đang chuẩn bị dữ liệu từ vựng và bài học…" hiện khoảng **10–20 giây**
   (ứng dụng nạp 680 bài học vào máy; trên máy ảo mất khoảng 17 giây tính cả khởi động). Hãy chờ. Nếu lỡ bấm Quay
   lại hoặc ứng dụng bị đóng giữa chừng, chỉ cần mở lại: ứng dụng tự làm lại bước này, không mất dữ liệu.
6. Từ đã học, lịch ôn, chuỗi ngày học, mục tiêu, câu hỏi đã lưu, cụm từ đã lưu, bài viết nháp và bản ghi âm luyện
   nói được giữ nguyên.

Nếu Android báo "Ứng dụng chưa được cài đặt" hoặc xung đột chữ ký: máy đang có một bản ký bằng khóa khác (ví dụ
bản debug). Hãy sao lưu dữ liệu, gỡ bản đó, cài RC3 rồi khôi phục từ file sao lưu.

## 3. Cài mới

Mở APK → Cài đặt → làm theo màn hình giới thiệu. Không cần tài khoản, không cần Internet. Ứng dụng không có
quyền truy cập Internet. Bản ghi âm luyện nói chỉ lưu trong máy.

## 4. Có gì mới so với RC2

* Đủ số bài theo kế hoạch: Speaking Part 1 **250**, Part 2 **100** (+44), Part 3 **150**; Writing Task 1 **60**
  (+18), Task 2 **120** (+53) – tổng **680** bài.
* Bổ sung các chủ đề còn mỏng: phát triển xã hội, di cư, chính sách công, nông nghiệp, quảng cáo; thêm các đề Task 2
  về việc làm, sức khỏe, tội phạm, văn hóa, gia đình, đọc sách.
* Gần 470 từ khóa mới có nghĩa tiếng Việt, giải thích tiếng Anh và câu ví dụ song ngữ; thêm collocation cho các
  từ khóa dùng nhiều.
* Mở bài Part 2 đa dạng hơn (bỏ kiểu mở đầu lặp lại "I'd like to …"); thay một câu hỏi Part 1 bị trùng ý.
* Mã nguồn ứng dụng không thay đổi so với RC2 (giữ nguyên bản sửa lỗi đứng ở màn hình khởi động).

## 5. Nên thử

* **Luyện tập → Speaking / Writing**: mở vài bài mới, bấm **Hiện bài mẫu**, chuyển **Tiếng Anh / Tiếng Việt / Song ngữ**.
* Chạm vào **từ được tô màu** → **Lưu vào từ vựng & flashcard**, sau đó ôn trong **Cụm từ đã lưu**.
* Task 1: xem biểu đồ, **Dạng bảng**, **Phóng to**.
* Part 2: **Luyện nói** với hẹn giờ 1 phút chuẩn bị + 2 phút nói, có thể ghi âm và nghe lại.
* Bật chế độ máy bay để kiểm tra ứng dụng hoạt động hoàn toàn ngoại tuyến.

## 6. Lưu ý

* Bài mẫu do AI viết để luyện tập, **không phải** tài liệu IELTS chính thức và **chưa được chấm điểm chính thức**.
  Nội dung mới chỉ được kiểm tra bằng công cụ tự động; chưa có giáo viên IELTS duyệt.
* Đề "dự đoán / gần đây" chỉ mang tính tham khảo, có ghi nguồn và ngày, không phải đề thi chính thức.
* Bản này mới được kiểm thử trên máy ảo Android 16; chưa thử trên điện thoại thật.
