# Việt hóa Ganbare Goemon 2 (SNES) — Quán Game Xóm

Bản Việt hóa trọn bộ cốt truyện, hội thoại và giao diện cho tựa game **Ganbare Goemon 2: Kiteretsu Shougun Magginesu** (hệ máy Super Nintendo / SNES), thực hiện bởi **Quán Game Xóm**.

Kèm sẵn **công cụ cài đặt 1-Click cho Windows**: chỉ cần thả file game gốc vào cùng thư mục rồi bấm 1 cái là xong — **không cần cài phần mềm, không cần gõ lệnh**.

> **Lưu ý:** Gói này **chỉ chứa bản dịch và công cụ cài đặt**, không kèm theo file game gốc. Bạn cần tự tìm file game gốc rồi dùng công cụ bên dưới để ghép tiếng Việt vào.

---

## Tải về

- **[Tải gói Việt hóa 1-Click (Releases)](https://github.com/quangamexom/ganbare-goemon-2-viet-hoa-patch/releases/latest)**
- *(Hoặc bấm nút xanh **`<> Code`** ở góc trên bên phải trang này → chọn **`Download ZIP`**).*

---

## Hướng dẫn cài đặt siêu đơn giản (Windows — chỉ 3 bước)

### Bước 1: Giải nén gói Việt hóa
Bấm chuột phải vào file `.zip` vừa tải về → chọn **Extract All...** (hoặc **Giải nén ra thư mục**).
*(Đừng bấm chạy trực tiếp khi vẫn đang mở bên trong file nén nhé!)*

### Bước 2: Thả file game gốc vào cùng thư mục
Tìm tải file game gốc SNES bản tiếng Nhật có tên:
> **`Ganbare Goemon 2 - Kiteretsu Shougun Magginesu (Japan)`**

Copy file game gốc đó **thả thẳng vào chung thư mục** với file `BAM_VAO_DAY_DE_VIET_HOA.bat`.
- Hỗ trợ mọi đuôi quen thuộc: **`.sfc`**, **`.smc`**, thậm chí **để nguyên file `.zip`** tải về vẫn chạy được!
- Nếu bạn đang có sẵn bản tiếng Anh (bản v3), công cụ cũng tự nhận diện và chuyển sang tiếng Việt luôn.

### Bước 3: Bấm 1 cái là xong!
Bấm đúp chuột vào file **`BAM_VAO_DAY_DE_VIET_HOA.bat`**.

Chờ đúng **1 giây**, cửa sổ sẽ báo **THÀNH CÔNG** và tự tạo ra file mới tên là:
> **`Goemon2_Tieng_Viet.sfc`**

*(File game gốc của bạn vẫn được giữ nguyên, không bị sửa hay xóa.)*

---

## Cách mở game chơi

1. Mở một phần mềm giả lập SNES bất kỳ:
   - **Trên máy tính:** khuyên dùng **Snes9x**, **Mesen** hoặc **RetroArch**.
   - **Trên điện thoại (Android / iOS):** dùng **RetroArch** hoặc **Snes9x EX+**.
2. Chọn **Mở game (Open / Load Game)** → chọn file **`Goemon2_Tieng_Viet.sfc`** vừa tạo.
3. **Mẹo nhỏ:** Lần đầu chơi bản Việt hóa, hãy vào chơi mới từ đầu (đừng nạp file lưu nhanh / save-state cũ từ bản tiếng Nhật hay tiếng Anh kẻo chữ bị lỗi hiển thị).

---

## Dùng điện thoại, MacBook hoặc không dùng Windows?

Bạn không cần chạy file `.bat`, chỉ cần vá trực tiếp trên trình duyệt web (rất nhanh, không cần cài gì):
1. Mở trang web: **[RomPatcher.js](https://www.marcrobledo.com/RomPatcher.js/)**
2. Ô **ROM file:** chọn file game gốc bản Nhật của bạn.
3. Ô **Patch file:** chọn file **`data/Goemon2_VI_from_JP.ips`** trong thư mục vừa tải.
4. Bấm **Apply patch** để tải file game tiếng Việt về máy rồi mở lên chơi!

---

## Ảnh chụp trong game

![Hội thoại tiếng Việt](screenshots/showcase_thoai.png)

![Giao diện, bản đồ và bảng điều khiển](screenshots/showcase_giao_dien.png)

![Màn hình Game Over](screenshots/showcase_gameover.png)

---

## Nội dung đã Việt hóa

- Toàn bộ 412 đoạn hội thoại cốt truyện, làng mạc, tiệm đồ, quán ăn, nhà trọ, sòng bạc và trùm.
- Tên khu vực, 37 tên địa điểm trên bản đồ, 6 màn Truyền Thuyết, menu Nhật ký, HUD robot Impact và màn hình Game Over.
- Bộ chữ tiếng Việt có dấu rõ nét, dễ đọc.

*(Lưu ý: Bản dịch đã được kiểm tra kỹ trên nhiều cảnh và hội thoại, tuy nhiên chưa có lượt chơi rà xuyên suốt 100% từ đầu tới cuối game. Nếu gặp lỗi chữ hoặc câu thoại chưa tự nhiên, bạn cứ nhắn cho Quán Game Xóm để cập nhật thêm nhé!)*

---

<details>
<summary><b>Thông tin đối chiếu file game gốc (dành cho ai muốn kiểm tra kỹ)</b></summary>

Công cụ 1-click đã tự động kiểm tra sẵn giúp bạn. Phần này chỉ dành cho người muốn đối chiếu thủ công:

| File | Dung lượng | CRC32 | SHA-256 |
| --- | ---: | :---: | --- |
| Game gốc bản Nhật (`.sfc`) | 2.097.152 byte | `CA4C0219` | `E4BD981225F85628E9DB118E6C6591BEEF6D31EEE6389EA37674C455C39F9DFE` |
| Bản tiếng Anh v3 (`.sfc`) | 4.194.304 byte | `87AA6548` | `BC88239D0E297E8A1471B0EC4A97A585F6A439D888F72C6CC3B53C603B66D876` |
| Game tiếng Việt sau khi vá | 4.194.304 byte | `E80E18AF` | `9B63BB410F2D3E6A52AB68B3814F714AD2D407164887C662F35147359B06F720` |

*(Nếu file game gốc có thêm 512 byte header ở đầu kiểu `.smc`, công cụ 1-click cũng tự xử lý giúp bạn mà không cần tách thủ công.)*

</details>

---

## Credit

- **Việt hóa & Công cụ cài đặt 1-Click:** **Quán Game Xóm**
- **Bản dịch tiếng Anh tham chiếu:** DDSTranslation, Tom & FlashPV
- **Trò chơi gốc:** *Ganbare Goemon 2: Kiteretsu Shougun Magginesu* thuộc bản quyền của **Konami**
