# MirrorX — App Chiếu Màn Hình iPhone Sang PC (Độ Trễ Thấp)

Dự án iOS viết bằng Swift + ReplayKit + VideoToolbox (nén H.264 phần cứng, tối ưu chống văng RAM 50MB).

## 1. Cách tạo file `.ipa` tự động (Không cần máy Mac)
1. Tạo một Repository mới trên GitHub (để Public hoặc Private đều được).
2. Tải toàn bộ file và thư mục trong gói này lên repo đó (giữ nguyên thư mục `.github/workflows/build-ipa.yml`).
3. Vào tab **Actions** trên GitHub -> chọn workflow **Build MirrorX IPA** -> chờ khoảng 3–4 phút build xong.
4. Bấm vào bản chạy thành công -> tải mục **MirrorX-IPA** ở phần **Artifacts**, giải nén sẽ có file `MirrorX.ipa`.

## 2. Cách cài lên iPhone (Miễn phí bằng Apple ID)
1. Cài **iTunes** (bản từ trang chủ Apple) và **Sideloadly** trên Windows.
2. Cắm cáp iPhone vào PC, mở Sideloadly, kéo thả `MirrorX.ipa` vào, nhập Apple ID và bấm **Start**.
3. Trên iPhone: vào **Cài đặt > Cài đặt chung > Quản lý VPN & Thiết bị** -> Tin cậy tài khoản Apple ID.

## 3. Cách chiếu màn hình sang PC
1. Đảm bảo iPhone và PC dùng chung mạng Wi-Fi/LAN.
2. Trên PC: vào thư mục `PC_Receiver`, đảm bảo đã có Python và `ffplay.exe` (từ FFmpeg), rồi chạy `start_pc_receiver.bat`.
3. Xem địa chỉ **IP** hiện trên màn hình đen của PC (ví dụ `192.168.1.15`).
4. Mở app **MirrorX** trên iPhone -> nhập IP đó -> bấm **Lưu cấu hình** -> bấm nút tròn đỏ **Ghi màn hình** -> chọn **MirrorX Broadcast** -> **Bắt đầu truyền phát**.
