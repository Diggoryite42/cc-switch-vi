# Thêm Tiếng Việt vào CC Switch đang dùng

Dành cho **CC Switch 4.0.55 trên Windows x64**. Gói này thêm **Tiếng Việt** ngay dưới Türkçe và giữ đủ tám ngôn ngữ cũ. Bạn vẫn mở CC Switch bằng biểu tượng quen thuộc.

## Cài bằng một lệnh

Thoát hẳn CC Switch bằng **Quit CC Switch** ở khay hệ thống. Mở **PowerShell**, dán dòng sau và nhấn Enter.

~~~powershell
irm https://raw.githubusercontent.com/Diggoryite42/cc-switch-vi/v4.0.55-patch.1/install.ps1 | iex
~~~

Mở lại **CC Switch → Settings → General → Language → Tiếng Việt**. Ứng dụng tự lưu lựa chọn trong WebView. Nếu xóa dữ liệu WebView, bạn có thể cần chọn lại.

![Tiếng Việt nằm ngay dưới Türkçe](languages.png)

![Giao diện cài đặt sau khi chọn tiếng Việt và mở lại](settings.png)

## Trước khi cài

- Đây là bản vá cộng đồng. Lệnh chạy [mã PowerShell](install.ps1) từ GitHub và **thay đổi tài nguyên trong cc-switch.exe** vì ứng dụng đóng gói sẵn các bản dịch. Trình cài không tải EXE, không tạo ứng dụng hay lối tắt mới và không sửa dữ liệu tài khoản.
- Trình cài kiểm tra SHA-256 của EXE gốc, gói tài nguyên và kết quả trước khi thay tệp. Nếu mã băm không khớp, lệnh dừng. Bản gốc được lưu cạnh EXE với tên `cc-switch.exe.original-4.0.55.bak`.
- Menu gốc ở khay hệ thống, ghi chú phiên bản và một số thông báo từ dịch vụ có thể vẫn dùng ngôn ngữ khác. Bản dịch có sử dụng dịch máy.
- Cập nhật CC Switch có thể ghi đè bản vá. Tránh hạ phiên bản chỉ để dùng gói này.
- Nếu dùng thư mục tùy chỉnh, thay đường dẫn mẫu dưới đây bằng đường dẫn thực. Bạn cần quyền ghi vào thư mục cài đặt.

~~~powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/Diggoryite42/cc-switch-vi/v4.0.55-patch.1/install.ps1))) -ExePath 'D:\Apps\CC Switch\cc-switch.exe'
~~~

## Hoàn tác

Chọn lại ngôn ngữ cũ rồi thoát hẳn CC Switch. Dán lệnh sau vào PowerShell để phục hồi EXE gốc. Có thể thêm `-ExePath` như trên.

~~~powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/Diggoryite42/cc-switch-vi/v4.0.55-patch.1/install.ps1))) -Restore
~~~

## Tự kiểm chứng

[build.py](build.py) nén lại một nhóm tài nguyên web bằng Brotli để có chỗ cho [vi.json](vi.json). Chỉ hai mô-đun giao diện đổi nội dung sau khi giải nén, gồm danh sách ngôn ngữ và bộ nạp bản dịch. Mã máy và kích thước EXE giữ nguyên. Có thể tạo lại `vi.resources` từ thư mục repo với Python 3.12 và EXE gốc.

~~~powershell
python -m pip install Brotli==1.2.1
python build.py "$env:LOCALAPPDATA\Programs\CC Switch\cc-switch.exe"
Get-FileHash vi.resources
~~~

| Tệp | SHA-256 |
| --- | --- |
| EXE gốc | `025A6BC70F339B21ADD150AE9176E3D9690CC397CDBD9908BC8AE90818F4E7AA` |
| vi.resources | `0127329A0E74A6970D6BE4C3012A8CF323011D788EF87A826C028A1C16D91CC9` |
| EXE sau khi thêm tiếng Việt | `6D1102DF9BABEC272D07BC4E3651EB3251BDDCD62F32A2707EA17BD2399CDBD3` |

Tài nguyên từ [CC Switch 4.0.55](https://github.com/farion1231/cc-switch/releases/tag/v4.0.55) của Jason Young và các cộng tác viên, theo [giấy phép MIT](LICENSE). Bản dịch kế thừa một phần [đóng góp của luongs3](https://github.com/farion1231/cc-switch/pull/3713).
