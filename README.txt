MULTI-SIGNATURE WALLET — FINAL GANACHE PACKAGE
Theme: nền trắng, navy tím đậm, vàng neon. Giao diện toàn màn hình, điều hướng gọn, tập trung giao dịch.

CẤU HÌNH GANACHE
- RPC: http://127.0.0.1:7545
- Chain ID: 1337
- HTML tự lấy toàn bộ Account từ Ganache; không cần nhập địa chỉ Account thủ công.
- Contract address được lưu trong trình duyệt sau khi kết nối thành công.

CHẠY GIAO DIỆN
1. Giải nén ZIP vào một thư mục.
2. Mở Ganache bằng workspace MultiSigWallet_Project mà bạn vừa tạo. Không Reset workspace.
3. Mở PowerShell tại thư mục chứa index.html.
4. Chạy: python -m http.server 8000
5. Mở: http://127.0.0.1:8000/index.html
6. Bấm “Kết nối Ganache”, chọn Account ở góc trên.
7. Mặc định giao diện tích sẵn 3 Account đầu tiên làm Owner và M=2 để demo 2/3; bạn có thể đổi Owner và M trước khi Deploy.

DEPLOY SMART CONTRACT (CHỈ CẦN LÀM MỘT LẦN CHO WORKSPACE NÀY)
1. Mở https://remix.ethereum.org/
2. Tạo file MultiSigWallet.sol, copy nội dung file đi kèm ZIP vào.
3. Compile bằng Solidity 0.8.20.
4. Environment chọn Ganache/External HTTP Provider, RPC http://127.0.0.1:7545, Chain ID 1337.
5. Chọn Account deploy có ETH.
6. Trong HTML, chọn các Owner và M, bấm “Tạo tham số triển khai”.
7. Copy _owners (mảng JSON) và _requiredApprovals (số M) sang hai ô constructor của Remix.
8. Deploy. Copy địa chỉ contract mới từ Remix.
9. Dán địa chỉ đó vào mục “Kết nối Smart Contract” trên HTML và kết nối.

SAU KHI DEPLOY
- Tắt Remix không làm mất Smart Contract.
- Khi dùng lại: mở Ganache đúng workspace cũ, chạy HTML, bấm Kết nối Ganache và kết nối lại Contract.
- Địa chỉ Contract đã kết nối được lưu trong trình duyệt, nhưng vẫn cần bấm “Kết nối hợp đồng” để tải dữ liệu.
- Không Reset Ganache, không xóa workspace. Nếu Reset/tạo workspace khác thì contract cũ có thể không còn.
- ETH nạp vào địa chỉ Smart Contract, không phải địa chỉ Account Owner.
- Chỉ dùng ETH thử nghiệm trên Ganache local.

CHỨC NĂNG
- Kết nối Ganache và chọn Account.
- Chọn 2–10 Owner, chọn ngưỡng chữ ký M.
- Tạo tham số triển khai.
- Kết nối Smart Contract.
- Nạp ETH vào ví.
- Tạo giao dịch.
- Duyệt / thu hồi chữ ký.
- Thực thi khi đủ chữ ký và ví đủ số dư.
- Hiển thị danh sách Owner, người duyệt, trạng thái và lịch sử giao dịch.

LƯU Ý
Giao diện kết nối Ganache bằng JSON-RPC trực tiếp qua ethers.js v6. Cần mở Ganache và chạy web server trên máy của bạn. ChatGPT không thể tự truy cập Ganache local hoặc deploy thay bạn; phần Deploy lần đầu vẫn cần bạn xác nhận trong Remix.
