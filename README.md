# latex-report

Mẫu **báo cáo / khoá luận / đề án thạc sĩ** theo hướng dẫn HUIT `bmths-43` (hướng dẫn thực hiện đề án thạc sĩ).

| Quy định (bmths-43) | Cài trong mẫu |
|---|---|
| Times New Roman 13, giãn dòng 1.5 lines | `\setmainfont{Times New Roman}`, `fontsize=13pt`, `\onehalfspacing` |
| Lề trên 3, dưới 3, trái 3.5, phải 2 cm; A4 một mặt | `geometry`, `oneside` |
| Số trang giữa, phía trên | `\chead*{\pagemark}` |
| Tiểu mục tối đa 4 cấp; mỗi nhóm ≥ 2 tiểu mục | `secnumdepth=4` (nhóm ≥ 2 do người viết giữ) |
| Hình/bảng/phương trình đánh số theo chương; đầu đề bảng trên, hình dưới | `Hình 2.1.`, `Bảng 3.1.`, `(2.1)` |
| Tài liệu tham khảo IEEE theo thứ tự trích dẫn | `biblatex style=ieee` |
| Đóng bìa cứng, in chữ nhũ | Bìa chính nền xanh HUIT, khung + chữ vàng (theo mẫu bìa khoá luận của trường) |

Bìa xanh (bìa cứng) và gáy sách nằm ngang nằm riêng trong `bia-xanh.tex` (`latexmk -outdir=build bia-xanh.tex`), gửi tiệm in.

Bản xem trước đã build sẵn: [`preview/main.pdf`](preview/main.pdf) — 21 trang, cập nhật sau mỗi lần đổi mẫu.

Thứ tự trang trong main.tex: bìa lót, phụ bìa, trang hội đồng, nhiệm vụ, lời cảm ơn, tóm tắt + abstract, lời cam đoan, mục lục,
danh mục viết tắt / hình / bảng, Mở đầu, các chương, Kết luận và kiến nghị, công trình công bố, tài liệu tham khảo, phụ lục.
Báo cáo thường (không phải đề án): bỏ `\input` trang hội đồng và nhiệm vụ trong `main.tex`, đổi `\loaibaocao`, điền `\khoa`.

## Build
```powershell
.\setup-machine.ps1   # một lần mỗi máy
.\build.ps1           # -> build\main.pdf
.\build.ps1 -Watch    # build lại mỗi khi lưu
.\build.ps1 -Clean    # xoá file tạm
```

## Cấu trúc
```
main.tex              thông tin bìa + thứ tự các trang
bia-xanh.tex          bìa cứng và gáy sách, build riêng để gửi tiệm in
style/reportstyle.sty quy cách trường + bảng màu và kiểu chung cho hình vẽ
frontmatter/          bìa lót, phụ bìa, hội đồng, nhiệm vụ, cảm ơn, tóm tắt, cam đoan, viết tắt, công trình
chapters/             mở đầu, các chương, kết luận, phụ lục
figures/tikz/         mỗi hình một file .tex chỉ chứa tikzpicture (xem HUONG-DAN.md)
tools/ve-hinh.ps1     build thử một hình ra build-fig/<ten>/ kèm PNG để xem
```

## Hình vẽ
Hình nên vẽ bằng TikZ/pgfplots để sửa được và in nét. Hướng dẫn chi tiết (kích thước, màu theo nghĩa, kiểu có sẵn,
các lỗi hay gặp khi đặt tên vùng và biểu đồ) ở `figures/tikz/HUONG-DAN.md`.

```powershell
.\tools\ve-hinh.ps1 fig-quy-trinh   # -> build-fig\fig-quy-trinh\fig-quy-trinh-1.png
```

## Mở rộng
- Thêm chương: tạo `chapters/0N-ten.tex` rồi thêm `\input{chapters/0N-ten}` vào `main.tex`.
- Báo cáo thực tập / đồ án môn học: bỏ hai dòng `\input` trang hội đồng và nhiệm vụ, đổi `\loaibaocao`,
  điền `\khoa` và `\nganhmaso` theo bìa tương ứng.
- Tài liệu tham khảo: khai báo trong `refs.bib`, trích dẫn bằng `\cite{...}`; kiểu IEEE theo thứ tự trích dẫn.

