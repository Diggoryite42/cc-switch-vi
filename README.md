# CC Switch tiếng Việt

Bản cộng đồng cho **Windows 10/11 x64**, dựa trên [CC Switch 4.0.55](https://github.com/farion1231/cc-switch/releases/tag/v4.0.55). Thêm **Tiếng Việt** vào danh sách ngôn ngữ, menu khay hệ thống và bảng điều khiển nhanh. Vẫn chọn được các ngôn ngữ gốc.

## Cài bằng một lệnh

Mở **PowerShell** bằng tài khoản thường, dán lệnh này rồi nhấn Enter.

~~~powershell
irm https://raw.githubusercontent.com/Diggoryite42/cc-switch-vi/v4.0.55-vi.1/install.ps1 | iex
~~~

1. Nếu CC Switch đang mở, nhấp chuột phải vào biểu tượng ở khay hệ thống và chọn **Quit CC Switch**.
2. Mở Start, tìm **CC Switch VI**.
3. Vào **Settings → General → Language → Tiếng Việt**. Lựa chọn được lưu tự động.

Lệnh trên chạy [mã PowerShell](install.ps1) tải từ GitHub. Bạn có thể đọc trước hoặc [tải EXE thủ công](https://github.com/Diggoryite42/cc-switch-vi/releases/tag/v4.0.55-vi.1). Bản cộng đồng chưa ký số. Trình cài kiểm tra SHA-256 của EXE, đặt ứng dụng trong `%LOCALAPPDATA%\Programs\CC Switch VI` và tạo lối tắt trong Start. Ứng dụng cần Microsoft Edge WebView2 Runtime.

**Lưu ý về dữ liệu**  
Hai bản có tệp chương trình riêng nhưng dùng chung cấu hình, tài khoản và cơ sở dữ liệu CC Switch. Thay đổi trong ứng dụng có thể ảnh hưởng đến cả hai bản. Chỉ mở một bản mỗi lần. Nếu bạn đang dùng phiên bản khác, hãy sao lưu trước và tránh mở dữ liệu của bản mới hơn bằng 4.0.55.

## Gỡ bản tiếng Việt

Thoát CC Switch VI từ khay hệ thống rồi chạy trong PowerShell.

~~~powershell
irm https://raw.githubusercontent.com/Diggoryite42/cc-switch-vi/v4.0.55-vi.1/uninstall.ps1 | iex
~~~

Lệnh gỡ giữ nguyên ứng dụng gốc và dữ liệu dùng chung.

## Bản dịch và mã nguồn

- [vi.json](vi.json) chứa 5.093 chuỗi giao diện. Một phần được dịch máy và có thể còn câu chưa tự nhiên. Một số thông báo nội bộ, nội dung từ nhà cung cấp và ghi chú phiên bản có thể vẫn hiện bằng ngôn ngữ gốc.
- [vietnamese.patch](vietnamese.patch) đăng ký ngôn ngữ, thêm bản dịch khay hệ thống và các bài kiểm thử. CC Switch đóng gói giao diện khi biên dịch nên không thể chỉ chép JSON cạnh EXE.
- Bản phát hành này cố định ở 4.0.55. Các bản cập nhật chính thức có thể chưa có tiếng Việt.

### Tự biên dịch

Dùng Developer PowerShell for VS 2022 (x64) với C++ Build Tools, Windows SDK, Rust MSVC, Node.js và pnpm 10.12.3. Từ thư mục repo này, chạy từng lệnh dưới đây và dừng nếu gặp lỗi.

~~~powershell
git clone --depth 1 --branch v4.0.55 https://github.com/farion1231/cc-switch.git upstream
git -C upstream rev-parse HEAD
# 82082b4c32a037206b04cfa071ebbde67ec785dd
git -C upstream apply --check ../vietnamese.patch
git -C upstream apply ../vietnamese.patch
Copy-Item vi.json upstream/src/i18n/locales/vi.json
Set-Location upstream
pnpm install --frozen-lockfile
pnpm vitest run tests/config/languages.test.ts tests/config/localeParity.test.ts tests/config/localeCoverage.test.ts tests/i18n tests/hooks/useSettingsForm.test.tsx tests/components/Vietnamese.test.tsx
pnpm run build:renderer
$env:CARGO_PROFILE_RELEASE_LTO = 'false'
cargo build -j 2 --config profile.release.package.cc-switch.codegen-units=256 --config profile.release.package.cc-switch.opt-level=1 --release --locked --features tauri/custom-protocol --manifest-path src-tauri/Cargo.toml
~~~

Tệp đầu ra là `upstream/src-tauri/target/release/cc-switch.exe`. Khi dùng riêng, đặt một tệp `portable.ini` cạnh EXE để ứng dụng nhận diện bản portable.

### Ghi công

[CC Switch](https://github.com/farion1231/cc-switch) của Jason Young và các cộng tác viên, theo [giấy phép MIT](LICENSE). Bản dịch kế thừa các câu còn phù hợp từ [đóng góp tiếng Việt của luongs3](https://github.com/farion1231/cc-switch/pull/3713).
