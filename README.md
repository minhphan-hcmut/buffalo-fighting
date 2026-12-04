# Chọi trâu: Đấu trường lễ hội

Game 3D low-poly về hội chọi trâu Đồ Sơn: hai ông trâu đấu nhau bằng khí thế và sức, không có
máu me. Chơi Solo với AI (Mùa hội 5 vòng, Đấu tự do, Sân tập) hoặc LAN 1v1. Phiên bản **1.0.0**,
có tiếng Việt (mặc định) và tiếng Anh.

## Chơi ngay (Windows, không cần cài gì)

1. Tải `buffalo-fighting.exe` (khoảng 143 MB) ở trang
   **[Releases](https://github.com/minhphan-hcmut/buffalo-fighting/releases/latest)**.
2. Nhấp đúp để chạy. Nếu Windows báo *"Windows protected your PC"* (file chưa ký số), bấm
   **More info → Run anyway**.
3. Lần đầu vào trận có thể chờ vài giây ở màn **ĐANG VÀO SÂN** trong lúc card đồ họa chuẩn bị.

Cấu hình: Windows 10/11 64-bit, card đồ họa hỗ trợ OpenGL 3.3 (laptop văn phòng có card tích hợp
vẫn chạy được; game tự chọn đồ họa Thấp ở lần chạy đầu).

**Mới chơi:** vào **Sân tập** trước để tập từng đòn, rồi chơi **Solo · Mùa hội**.

Muốn chạy từ mã nguồn bằng Godot, hoặc gặp lỗi: xem [`HUONG_DAN_CHAY.md`](HUONG_DAN_CHAY.md).

## Điều khiển (bàn phím + chuột)

| Phím mặc định | Tác dụng |
|---|---|
| `W A S D` | Đi theo hướng camera |
| Chuột | Xoay camera và hướng trâu |
| Chuột trái | **Húc** |
| `Space` | **Hổ lao** (lao tới) |
| `G` | **Gạt sừng** (gạt đúng lúc thì được phản đòn) |
| Giữ chuột phải | **Ghìm** (đỡ đòn) |
| Khi khóa sừng | `W A S D` đẩy · chuột trái **Móc** · chuột phải **Nhả** |
| `Esc` | Tạm dừng, mở Cài đặt; click chuột trái để khóa chuột lại |
| `F12` | Chụp màn hình |

Đổi phím ở **Cài đặt → Điều khiển** (trừ `Esc`, `F12`). Đổi ngôn ngữ ở **Cài đặt → Điều khiển →
Ngôn ngữ / Language**.

**Luật ngắn gọn:** hạ **khí thế** đối thủ về 0 để nó lui sới là thắng. Hết 90 giây thì bên khí thế
cao hơn thắng; bằng nhau thì bốc thăm. Mọi đòn tốn **sức**, nghỉ thì hồi. Chi tiết ở **Cách chơi**
trong menu.

## Chơi LAN

Hai máy Windows cùng mạng Wi-Fi/LAN, cùng bản game:

1. Máy A: **LAN → Tạo phòng**. Phòng chờ hiện địa chỉ IPv4 của máy A (port 7777).
2. Máy B: **LAN → Vào phòng**, nhập địa chỉ đó.
3. Lần đầu Windows Firewall hỏi quyền: chọn cho phép ở mạng **Private**.

## Ghi nguồn và khai báo AI

- Tài nguyên bên ngoài (Kenney, Quaternius, Poly Haven, ...): màn **THỰC HIỆN** trong game và
  [`docs/ASSET_CREDITS.csv`](docs/ASSET_CREDITS.csv).
- Công cụ AI đã dùng: [`docs/AI_USAGE.md`](docs/AI_USAGE.md).
- Thay đổi so với GDD v0.7 kèm lý do: [`docs/CHANGELOG_GDD.md`](docs/CHANGELOG_GDD.md).

---

## Dành cho người phát triển

Engine: **Godot 4.7.2 Standard** (không dùng bản .NET), renderer GL Compatibility. Mở
`project.godot`; scene chính `res://scenes/main_menu.tscn`. GDD chuẩn:
[`docs/GDD_Choi_Trau_v0.7.md`](docs/GDD_Choi_Trau_v0.7.md).

### Cấu trúc

Chi tiết từng file, luồng một trận và "muốn sửa X thì mở đâu":
[`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md).

- `scenes/`: menu, lobby, arena và trâu.
- `scripts/core/`: mô phỏng trận đấu (trâu, combat, khóa sừng, sân, input, mạng) và lớp trình bày
  chỉ đọc (chuyển động trâu, hiệu ứng, âm thanh, camera, đoạn kết, dựng sân và Phần Lễ).
- `scripts/ai/`: FSM AI. `scripts/network/`: ENet Host/Join. `scripts/ui/`: menu, lobby, HUD, Phần Lễ.
- `data/`: mọi con số chỉnh được. `balance.json` (luật chơi), `presentation.json` (hình, tiếng, HUD,
  chuyển động trâu), `levels.json`, `ai_profiles.json`, `ceremony.json`, `audio.json`,
  `credits.json` (màn THỰC HIỆN), `lang/en.po` (bản dịch tiếng Anh).
- `assets/characters/buffalo_hero/buffalo_hero.glb`: model trâu trong game; nguồn
  `assets/blender/ancient_east_water_buffalo_HERO.blend`. Game dựng bộ xương (chân, cổ, hông) lúc
  chạy, nên model không cần rig.
- `assets/characters/buffalo/buffalo.glb`: model dự phòng, game không load.
- `assets/audio/`, `assets/environment/` (rào tre, cỏ, cây), `assets/textures/`, `assets/shaders/`.
- `assets/source/`, `assets/blender/`: nguồn asset, Godot không import và không đóng gói.
- `tests/`: test headless GDScript. `tools/`: chạy test, mô phỏng cân bằng, script Blender.

### Test

```sh
bash tools/run_tests.sh                                        # toàn bộ, dòng cuối "N checks, 0 failed"
godot --headless --path . --script res://tests/combat_test.gd  # chạy lẻ một test
```

Trên Windows chạy bằng Git Bash. Log từng test nằm ở `.godot/test-logs/`.

### Build file exe

Cần export templates Godot 4.7.2 (*Editor → Manage Export Templates*). Kết quả là một file exe đã gói
mọi tài nguyên, nằm trong `build/` (không commit):

```sh
godot --headless --path . --export-release "Windows Desktop" build/windows/buffalo-fighting.exe
```

Build lại sau mọi thay đổi code rồi mới đăng bản mới lên Releases.

### Thêm hoặc đổi chữ trên màn hình

Chữ tiếng Việt trong code và `data/` là khóa dịch. Thêm cặp `msgid` (tiếng Việt) / `msgstr` (tiếng
Anh) vào `data/lang/en.po`; `tests/language_test.gd` báo chuỗi nào còn thiếu bản dịch.

### Tái tạo asset môi trường

Chạy game không cần bước này. Chỉ dùng khi sửa nguồn rào tre hoặc cỏ (cần Blender trong PATH):

```sh
blender --background --disable-autoexec assets/blender/bamboo_fence.blend \
  --python tools/export_bamboo_fence.py -- --output assets/environment/bamboo_fence.glb
blender --background --disable-autoexec --python tools/import_sparse_grass.py -- \
  --source assets/source/sparse_grass_4k.blend.zip --output assets/environment/sparse_grass
```

ZIP cỏ gốc (`sparse_grass_4k.blend.zip`) quá lớn cho GitHub nên chỉ giữ trên máy; đặt vào
`assets/source/` nếu cần tái tạo. Không ghi đè file `.import` của texture sân: chúng cần
`mipmaps/generate=true` để không nhiễu khi nhìn xa.
