# Hướng dẫn vẽ hình (TikZ, pgfplots)

Mục tiêu: hình học thuật, sạch, dịu, in đen trắng vẫn đọc được, cùng một ngôn ngữ thị giác cho cả báo cáo.

## Khung file
- Mỗi hình một file `figures/tikz/<ten>.tex`, **chỉ chứa** `\begin{tikzpicture} … \end{tikzpicture}` (biểu đồ thì
  `axis` nằm trong tikzpicture). Không `figure`, không `\caption`, không `\label`, không `\centering` — ba thứ đó đặt ở chương.
- Tên file theo label trong chương: `fig:3-1` → `fig-3-1.tex`, `fig:quy-trinh` → `fig-quy-trinh.tex`.
- Chương nạp hình bằng `\input{figures/tikz/<ten>}` trong môi trường `figure`.
- Build thử một hình: `.\tools\ve-hinh.ps1 <ten>` (chạy từ thư mục gốc repo). Script in lỗi, Overfull,
  kích thước (`KICH-THUOC: rong=… cao=…`) và đường dẫn PNG 120 dpi ở `build-fig\<ten>\`. **Phải xem PNG** sau mỗi lần build.
- Kiểu và màu dùng chung nằm trong `style/reportstyle.sty` (mục "Bảng màu và kiểu chung cho hình vẽ"). Không định nghĩa
  màu mới trong file hình; không `\tikzset` đè kiểu chung. Được thêm kiểu cục bộ trong `[ ]` của tikzpicture.

## Kích thước
- Rộng ≤ `\linewidth` = 15,5 cm (vượt thì log báo `Overfull \hbox`). Ưu tiên 12–15 cm, hình nhỏ 8–11 cm.
- Cao ≤ 11 cm để hình còn chung trang với chữ; sơ đồ nhiều tầng có thể tới 13 cm.
- Không `scale=` hay `transform shape` cho cả hình (chữ sẽ lệch cỡ). Chỉnh bằng `node distance`, `minimum width`, `text width`.

## Chữ
- Font mặc định của tài liệu (Times). Chữ trong hộp `\footnotesize` (kiểu `hop` đã đặt), nhãn cạnh `\scriptsize` (kiểu `nhan`),
  tên vùng `\footnotesize\bfseries` (kiểu `tenvung`). Không nhỏ hơn `\scriptsize`.
- Chữ đen trên nền nhạt. Chữ trắng chỉ trong `hopdam` và nút tròn `buoc`.
- Không tiêu đề trong hình, không chú thích dài dưới hình (đưa vào caption hoặc bỏ).
- Tiếng Việt viết thường đúng chuẩn, chỉ viết hoa đầu câu/nhãn và tên riêng. Tên sản phẩm, tên chuẩn giữ nguyên cách viết
  (FastAPI, PostgreSQL, Docker Compose, gRPC, JSON…). Từ mượn viết thường trong cụm tiếng Việt: worker, pipeline, token,
  embedding, gateway.
- Định danh trong mã (tên hàm, khóa, tệp) dùng `\texttt{}`; gạch dưới phải escape `\_`.
- Dùng gạch nối `--` cho khoảng (2--4 giây), dấu phẩy thập phân (4,95), dấu chấm nghìn (1.755).

## Màu theo nghĩa (dùng tên màu, không mã hex)
| Màu | Dùng cho |
|---|---|
| `hxanh` | người dùng, client, luồng chính; chuỗi 1 trong biểu đồ |
| `htim` | điều phối, định tuyến, luồng xử lý nền |
| `hngoc` | worker, truy xuất, dịch vụ nội bộ |
| `hcam` | hàng đợi, sự kiện bất đồng bộ; chuỗi 2 trong biểu đồ |
| `hhong` | mô hình, dịch vụ ngoài, cảnh báo/lỗi |
| `hla` | lưu trữ, cơ sở dữ liệu, kết quả đạt |
| `hxam` | mũi tên, nhãn phụ, chú giải, thành phần trung tính |
| `hvang` | chỉ khi thật cần nhấn một ghi chú; tránh |

Một hình dùng tối đa 4 màu (không kể `hxam`). Cùng một thành phần phải cùng màu ở mọi hình.

## Kiểu có sẵn (reportstyle.sty)
- `hop`, `hop=<màu>`: hộp nền nhạt 10 %, viền 0,7 pt, bo 2,5 pt. `hopdam=<màu>`: hộp đậm chữ trắng. `hopmo`: hộp trắng viền xám.
- `vung=<màu>` + `fit=(a) (b)`: vùng/tầng nền 4 %, viền liền mảnh. Vẽ vùng trong `\begin{scope}[on background layer] … \end{scope}`
  để nằm dưới hộp. Tên vùng đặt **ngoài** scope đó.
- `mui=<màu>`: mũi tên liền (gọi đồng bộ, luồng chính). `muidut=<màu>`: nét đứt (bất đồng bộ, phản hồi). `muihai`: hai đầu.
- `nhan`: nhãn cạnh có nền trắng mờ để không bị đường cắt. Đặt `node[nhan, above]` hoặc `pos=0.3`, `sloped` khi cần.
- `csdl=<màu>`: hình trụ cơ sở dữ liệu. `buoc=<màu>`: nút tròn đánh số bước. `chugiai`: chữ chú giải.
- `\nguoihinh{(x,y)}{<màu>}{Nhãn}`: hình người tác nhân nét mảnh (sơ đồ ca sử dụng).
- Biểu đồ: `\begin{axis}[bieudo, …]`: trục trái/dưới, lưới ngang màu `hluoi`, số kiểu Việt, legend không khung.

## Tên vùng (dễ sai)
Vùng `fit` chỉ vừa khít các hộp, nên chỗ cho tên vùng phải tự tạo:
- Nới vùng theo chiều dọc: `\node[vung=hxanh, fit=(a) (b), inner ysep=15pt] (v) {};` — chừa một dải phía trên (và dưới).
- Đặt tên ở **giữa** mép trên, không ở góc trên-trái: `\node[tenvung=hxanh, anchor=north] at (v.north) {Tầng …};`
  Tên ở góc trên-trái sẽ bị mũi tên dọc giữa hai tầng cắt ngang chữ (đã gặp khi thử).
- Khoảng cách hai tầng phải lớn hơn `2 × inner ysep` cộng một dòng chữ: dùng `below=2.1cm` trở lên với `inner ysep=15pt`.
- Cú pháp `fit=(a) ([yshift=14pt]a.north)` **không hợp lệ** — TikZ báo `Cannot parse this coordinate`. Dùng `inner ysep`,
  hoặc một điểm tính bằng calc: `fit=(a) (b) ($(a.north)+(0,14pt)$)`.

## Bố cục sơ đồ
- Căn theo lưới: `positioning` với `node distance` đều; các hộp cùng hàng cùng `minimum height`, cùng cột cùng `minimum width`.
- Cạnh thẳng hoặc gấp khúc vuông (`-|`, `|-`), tránh chéo. Không để hai đường chồng nhau; không để nhãn đè lên đường hay hộp khác.
- Không bóng đổ, không gradient, không viền kép, không nền bão hòa lớn.
- Chú giải (legend) chỉ khi có ≥ 2 loại nét hoặc màu cần phân biệt; đặt một dòng nhỏ dưới hình, kiểu `chugiai`.
- Sơ đồ tuần tự: đầu cột `hopdam` theo màu vai trò, lifeline nét đứt `hxam!50`, mũi tên gọi liền, trả về nét đứt, nhãn `nhan`
  trên mũi tên, khoảng cách dòng đều 0,7–0,8 cm.
- Sơ đồ ca sử dụng: khung hệ thống `vung`, ca sử dụng là `ellipse` nền 10 %, tác nhân bằng `\nguoihinh`, đường nối mảnh `hxam!70`.
- Luồng có bước: đánh số bằng `buoc` ở góc hộp, theo thứ tự đọc trái→phải, trên→dưới.

## Biểu đồ (pgfplots)
- Cột bắt đầu từ 0, không cắt trục. Dải số liệu hẹp thì **không** vẽ cột cắt trục; dùng dot plot/lollipop nằm ngang trên thang đầy đủ.
- Một chuỗi: một màu `hxanh`, không legend. Hai chuỗi: `hxanh` và `hcam`, luôn có legend (một dòng, không khung). Không quá ba chuỗi.
- Cột (`ybar`) rộng 0,3–0,45 cm, `draw=none`, dùng `area legend` để ô chú giải là khối màu chứ không phải hình que.
- Nhãn giá trị: chỉ ghi khi cột đủ rộng để hai số kề nhau không dính. Hai chuỗi có nhãn gần nhau thì bỏ `nodes near coords`
  (số đã có trong bảng) hoặc nới `bar width`/`enlarge x limits`. Chữ `\scriptsize` màu `hxam`, không xoay, không mang màu của chuỗi.
- Legend đặt chỗ không đè lên cột/đường: `legend style={at={(0.5,1.02)}, anchor=south}` phía trên khung.
- Đường (line): 1 pt, marker tròn ≥ 2 pt có viền trắng; ghi giá trị ở điểm cuối hoặc điểm cực trị.
- Không lưới đứt, không viền khung, không tiêu đề trong hình.

## Quy trình cho mỗi hình
1. Đọc caption và đoạn văn nhắc tới hình trong chương để nắm nội dung; xem bản render hiện tại (`build/main.pdf`) để biết bố cục đang có.
2. Giữ nguyên **nội dung**: cùng thành phần, cùng nhãn ý nghĩa, cùng số liệu, cùng quan hệ. Được đổi cách bố trí, màu, cỡ,
   gộp nhãn cho gọn, sửa chính tả/thuật ngữ. Không thêm thành phần không có trong chương, không bịa số.
3. Viết `figures/tikz/<ten>.tex`, chạy `.\tools\ve-hinh.ps1 <ten>`, xem PNG, sửa cho đến khi: không lỗi, không Overfull,
   không chữ tràn hộp, không nhãn đè, kích thước đạt, màu đúng bảng. Thường cần 2–4 vòng.
