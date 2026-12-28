# gamekit

Bộ 9 skill cho Claude Code để làm game hành động góc nhìn trên xuống bằng Godot 4, từ ý tưởng tới file zip gửi cho bạn bè.

Bộ này được rút ra từ quá trình làm The Torch, một game nhập vai HD-2D. Ngoài phần hướng dẫn cho Claude, nó có một khung game chạy được ngay và các công cụ để vẽ nhân vật, làm âm thanh, kiểm tra, cân bằng và đóng gói.

*English: nine Claude Code skills for making top-down HD-2D action games in Godot 4, with a playable template and working tools. The skills themselves are written in English; this page is in Vietnamese.*

![Game mẫu do gamekit dựng](docs/game_mau.jpg)

Hình trên là game vừa dựng xong bằng một lệnh, không chỉnh gì thêm, trừ con cóc ở góc trên bên phải: nó được thêm vào theo [bài mẫu](gamekit-start/references/example-foe.md).

## Mục lục

- [Cần có trên máy](#cần-có-trên-máy)
- [Cài đặt](#cài-đặt)
- [Cách dùng](#cách-dùng)
- [Chín skill](#chín-skill)
- [Dựng game mới](#dựng-game-mới)
- [Lệnh hay dùng trong một game](#lệnh-hay-dùng-trong-một-game)
- [Quy trình làm một game](#quy-trình-làm-một-game)
- [Vẽ bằng máy chủ có GPU](#vẽ-bằng-máy-chủ-có-gpu)
- [Cấu trúc repo](#cấu-trúc-repo)
- [Sửa bộ skill](#sửa-bộ-skill)
- [Đã kiểm tra tới đâu](#đã-kiểm-tra-tới-đâu)
- [Gặp lỗi](#gặp-lỗi)
- [Giấy phép](#giấy-phép)

## Cần có trên máy

| Thứ | Để làm gì |
|---|---|
| [Claude Code](https://claude.com/claude-code) | Đọc và dùng các skill |
| Godot 4.4 trở lên (bộ này làm và thử trên 4.7) | Chạy game |
| Export templates cùng phiên bản với Godot | Xuất file chạy được. Trong Godot: Editor → Manage Export Templates |
| Python 3.10 trở lên, kèm `numpy scipy pillow` | Vẽ nhân vật, làm âm thanh, dựng game |
| bash (trên Windows là Git Bash) | Chạy các file `.sh` |
| `ffmpeg` | Nhạc và quay phim |

```bash
pip install numpy scipy pillow
```

Script tự tìm Godot trong PATH và ở chỗ cài của winget. Nếu không thấy thì chỉ đường cho nó: `export GODOT=/duong/dan/toi/godot`.

## Cài đặt

```bash
git clone https://github.com/thaianh20021/gamekit-skills.git
cd gamekit-skills
python install.py
```

Các skill được chép vào `~/.claude/skills`. Trình cài chỉ thay những thư mục của bộ này. Nếu đã có một skill khác trùng tên, nó dừng lại và báo.

| Lệnh | Việc |
|---|---|
| `python install.py` | Cài, hoặc cài đè bản cũ |
| `python install.py --check` | Chỉ soát xem bộ skill có lỗi không |
| `python install.py --to THU_MUC` | Cài vào thư mục khác, ví dụ `.claude/skills` của riêng một dự án |

Nếu phiên Claude đang mở chưa thấy skill thì mở phiên mới. Gỡ cài đặt: xoá các thư mục `gamekit*` trong `~/.claude/skills`.

## Cách dùng

Nói với Claude như bình thường, nó tự chọn skill:

> Làm cho t một game hành động góc nhìn trên xuống, tên là Đèn Đầm Lầy

> Thêm một con quái biết ném đá

> Con trùm này dễ quá, đo lại xem

> Đóng gói gửi cho bạn

Muốn gọi thẳng thì gõ `/gamekit`, hoặc tên một skill trong bảng dưới.

## Chín skill

| Skill | Lo việc gì | Công cụ kèm theo |
|---|---|---|
| [`gamekit`](gamekit/SKILL.md) | Cả quy trình: chốt hướng, chia chặng, làm việc với chủ game, chia việc cho nhiều agent, các bài học từ game trước | |
| [`gamekit-start`](gamekit-start/SKILL.md) | Dựng game mới, thêm vùng đất, quái, vũ khí, hệ thống; các bẫy của GDScript; tốc độ khung hình | `new_game.py`, khung game |
| [`gamekit-figures`](gamekit-figures/SKILL.md) | Nhân vật, quái, thú có chuyển động cả người, vẽ hoàn toàn bằng code | `cast.py`, `doll.py`, `moves.py`, `shoot.py` |
| [`gamekit-art`](gamekit-art/SKILL.md) | Biến hình AI vẽ thành đồ vật, biểu tượng, nền đất dùng được | `cutout.py`, `texture.py`, `lab.sh` |
| [`gamekit-sound`](gamekit-sound/SKILL.md) | Tiếng động và nhạc tạo từ code, có đo đạc | `sounds.py`, `music.py`, `check_sounds.py` |
| [`gamekit-test`](gamekit-test/SKILL.md) | Viết bài kiểm tra trước, chụp hình để xem, cho máy bấm bừa | `run_all.sh`, `gd_traps.py`, `sheet.py`, `failed.py` |
| [`gamekit-balance`](gamekit-balance/SKILL.md) | Người chơi giả ở ba trình độ đánh nhiều trận rồi ra bảng | `bots.sh`, `bots_sum.py` |
| [`gamekit-text`](gamekit-text/SKILL.md) | Lời thoại tự nhiên, dịch, tìm câu chưa dịch | `missing.py`, `merge.py` |
| [`gamekit-ship`](gamekit-ship/SKILL.md) | Xuất game, thử bản đã đóng gói, nén zip, đọc báo lỗi của người chơi | `ship.sh`, `read_report.py` |

## Dựng game mới

Claude tự chạy bước này khi bạn nhờ làm game. Tự chạy cũng được:

```bash
python ~/.claude/skills/gamekit-start/scripts/new_game.py D:/game/den_dam_lay "Đèn Đầm Lầy" --lang vi --slug DenDamLay
```

| Tham số | Ý nghĩa |
|---|---|
| Thư mục | Nơi đặt game mới |
| Tên game | Hiện ở màn hình đầu, sau này đổi được |
| `--lang vi` hoặc `en` | Ngôn ngữ gốc của các câu trong code |
| `--slug` | Tên file chạy và tên thư mục lưu game. Chọn xong thì đừng đổi, đổi là mất chỗ lưu cũ |
| `--no-build` | Chỉ chép file, không tạo hình và tiếng |

Script chép khung, gom công cụ của các skill khác vào `tools/`, tạo hình và âm thanh rồi chạy toàn bộ kiểm tra. Việc này mất khoảng một phút và phải kết thúc bằng chữ `READY`.

Game mới có sẵn:

- Hai vùng đất ban đêm nối với nhau, một nơi có tường phải đi vòng
- Nhân vật đi, chạy, né, đánh ba đòn, ngã rồi tỉnh lại bên lửa
- Hai loại quái có báo trước khi đánh và có thanh thế để làm choáng
- Lưu game, màn hình đầu, tạm dừng, cài đặt, đổi phím, tay cầm
- Tiếng Việt và tiếng Anh
- Âm thanh, và nhạc lớn dần khi vào trận
- F8 tạo một file zip báo lỗi, có hình, nhật ký và bản lưu. File chỉ nằm trên máy, không tự gửi đi đâu

Phím mặc định:

| Việc | Bàn phím và chuột | Tay cầm |
|---|---|---|
| Đi | W A S D | Cần trái |
| Chạy | Shift | Nhấn cần trái |
| Đánh | Chuột trái | X |
| Né | Space | B |
| Dùng, đốt lửa, nghỉ | E | A |
| Menu | Esc | Start |
| Báo lỗi | F8 | |

## Lệnh hay dùng trong một game

Chạy trong thư mục của game.

| Lệnh | Việc |
|---|---|
| `bash run.sh play` | Chơi |
| `bash run.sh import` | Nạp lại hình và tiếng sau khi tạo mới |
| `bash run.sh t fight` | Chạy một nhóm kiểm tra |
| `bash tools/run_all.sh` | Chạy tất cả |
| `bash run.sh shot` | Chụp hình trong game vào `out/shots/` |
| `bash run.sh film tour` | Quay phim |
| `python tools/figures/cast.py look hero` | Xem mọi động tác của một nhân vật |
| `python tools/figures/cast.py build hero` | Tạo bộ hình của nhân vật đó cho game |
| `python tools/sound/check_sounds.py` | Đo âm thanh |
| `bash tools/bots.sh "husk slime" "1 2" "new mid good" 8` | Cho người chơi giả đánh thử |
| `python tools/text/missing.py en` | Các câu chưa có tiếng Anh |
| `bash tools/ship.sh` | Kiểm tra, xuất và nén game vào `dist/` |

Tối đa ba bản game chạy cùng lúc, lệnh thứ tư tự chờ. Đổi số này bằng `SLOTS=n`.

## Quy trình làm một game

1. **Hướng đi:** một trang `DIRECTION.md`, ghi cả những gì chủ game không muốn.
2. **Bản chơi được đầu tiên:** một nơi, một nhân vật, một con quái, có trong ngày đầu.
3. **Vẻ ngoài:** chốt nhân vật và ánh sáng trước khi vẽ nhiều.
4. **Bản thoả thuận tên gọi:** `design/00_contract.md` ghi tên các phần, sự kiện và dữ liệu.
5. **Hệ thống:** làm trọn từng thứ một. Một vũ khí phải đủ đòn, hình, tiếng, số, kiểm tra và chữ rồi mới sang cái sau.
6. **Thế giới và cốt truyện:** chia chặng, chặng nào cũng chơi được tới cuối.
7. **Chủ game chơi:** ảnh chụp và lời chê của họ dẫn dắt phần việc tiếp theo.
8. **Đóng gói thường xuyên.**

Mỗi thay đổi đều đi theo một vòng: viết bài kiểm tra, thấy nó hỏng, viết code, nhìn hình, chạy lại tất cả. Chi tiết ở [roadmap.md](gamekit/references/roadmap.md), [owner.md](gamekit/references/owner.md) và [lessons.md](gamekit/references/lessons.md).

## Vẽ bằng máy chủ có GPU

Phần này không bắt buộc. Nhân vật và âm thanh làm bằng code nên không cần GPU. Đồ vật, biểu tượng và nền đất có thể vẽ ở bất kỳ đâu rồi đưa qua `cutout.py` và `texture.py`.

![Đồ vật vẽ bằng FLUX.2 klein, đã cắt nền](docs/do_vat.png)

Nếu có máy riêng, nối được bằng khoá SSH:

```bash
bash tools/art/lab.sh setup              # tạo ~/.gamekit/lab.env để bạn điền địa chỉ
bash tools/art/lab.sh look               # xem các card
bash tools/art/lab.sh start              # mỗi card một tiến trình vẽ
bash tools/art/lab.sh job dam_lay < viec.tsv
bash tools/art/lab.sh stop
```

Mỗi dòng của `viec.tsv` là một hình, năm cột cách nhau bằng tab: tên, ảnh mẫu (hoặc `-`), cỡ, số ngẫu nhiên, câu mô tả.

Trên máy chủ cần Python có `torch diffusers transformers accelerate pillow` và model FLUX.2 klein. Tiến trình vẽ chỉ dùng phần card còn trống, tự rút khi card đầy và tự tắt sau 25 phút không có việc. Địa chỉ và khoá chỉ nằm trong `~/.gamekit/lab.env`, đừng đưa file đó lên git. Chi tiết: [server.md](gamekit-art/references/server.md).

## Cấu trúc repo

```
install.py              cài bộ skill
docs/                   hình cho trang này
gamekit/                quy trình chung
gamekit-start/
  SKILL.md              Claude đọc file này trước
  references/           đọc thêm khi cần: kiến trúc, bẫy GDScript, tốc độ, bài mẫu
  scripts/new_game.py   dựng game mới
  assets/template/      khung game
gamekit-figures/  gamekit-art/      gamekit-sound/
gamekit-test/     gamekit-balance/  gamekit-text/  gamekit-ship/
```

Skill nào cũng có `SKILL.md`, công cụ nằm trong `scripts/`. `new_game.py` cần các skill nằm cạnh nhau nên hãy cài cả bộ.

## Sửa bộ skill

1. Sửa trong repo này, đừng sửa bản đã cài trong `~/.claude/skills`.
2. `python install.py --check`
3. `python install.py`
4. Nếu có sửa khung game, dựng thử một game mới và chờ chữ `READY`.

Game đã dựng giữ bản công cụ riêng trong `tools/`, nên cập nhật bộ skill không tự đổi game cũ.

## Đã kiểm tra tới đâu

Thử trên Windows 10 với Godot 4.7:

- Dựng game mới bằng tiếng Việt và tiếng Anh, cả 7 nhóm kiểm tra đều đạt
- Thêm một con quái mới theo bài mẫu, cân bằng bằng người chơi giả
- Chụp hình, quay phim, đọc file báo lỗi
- Xuất game, thử bản đã đóng gói, mở và đóng file chạy ở cả hai thứ tiếng
- Vẽ trên máy chủ có GPU, vẽ theo ảnh mẫu, cắt nền, làm nền đất

Chưa thử:

- Chưa ai cầm chơi game mẫu từ đầu tới cuối
- Chưa thử với tay cầm thật
- Chưa chạy trên macOS hay Linux
- Khung mẫu mới có cấu hình xuất cho Windows

## Gặp lỗi

| Hiện tượng | Cách xử lý |
|---|---|
| `Godot not found` | Đặt biến `GODOT` trỏ tới file chạy của Godot |
| `the export made no pack` | Cài export templates đúng phiên bản Godot |
| `NO PICTURE YET of ...` | Nhân vật chưa có hình, game dùng tạm bóng xám. Chạy lệnh in ngay trong dòng đó |
| Code không chạy mà cũng không báo lỗi | `python tools/gd_traps.py`, rồi đọc [godot-traps.md](gamekit-start/references/godot-traps.md) |
| Kiểm tra báo `out of time` | Có chỗ chờ mãi trong bài được nêu tên |
| Hình cắt còn dính màu nền | Vẽ lại trên nền hồng `#FF00FF` phẳng, riêng cây lá thì dùng nền trắng |

## Giấy phép

Repo chưa chọn giấy phép cho phần code và tài liệu. Game làm bằng Godot phải kèm thông báo MIT của Godot, khung mẫu có sẵn trong `LICENSES.txt` và `ship.sh` tự đóng gói theo.
