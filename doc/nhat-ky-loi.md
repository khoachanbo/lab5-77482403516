# Nhat ky loi Lab 5

## Loi trong rtl/mul16.sv (buoc 2)

- Smoke test (make sim): PASS (206/206 phep nhan dung)
- tb_mul16 (make sim TB_TOP=tb_mul16), dong LOI dau tien: LOI [205000]: p=0 (0x00000000), mong doi=143 (0x0000008f)
- Tren dang song: phep nhan 13 * 11, thoi diem 205ns, ngo ra p = 0 (sai so voi 143) do cong vao b bi doi sang 0 (cua phep nhan ke tiep 0 * 0) trong luc bo nhan dang o trang thai CALC.
- Vi sao smoke test khong thay: smoke test giu nguyen a, b cho den khi nhan duoc ket qua (resp_valid = 1) moi gui phep nhan moi, nen b khong bi thay doi giua chung.
- Dong RTL sai va cach sua: dong 57 `rtl/mul16.sv` dung `if (b[cnt])` (doc truc tiep cong vao b) -> sua thanh `if (mplier[0])` (doc tu thanh ghi mplier da chot).

## 5 ban RTL cua giang vien

| Ban | Smoke test (make bug N=..) | tb_mul16 (make bug N=.. TB_TOP=tb_mul16) |
|-----|--------------------------------|------------------------------------------|
| 1   | PASS                               |                                          |
| 2   | FAIL                               |                                          |
| 3   | PASS                               |                                          |
| 4   | PASS                               |                                          |
| 5   | PASS                               |                                          |
- Nhan xet: Smoke test khong bao gio thu backpressure (`resp_ready` luon bang 1) va khong gui yeu cau lien tuc khi bo nhan dang ban (`req_valid` chi bat khi ranh).
## Ban 1

- Dong LOI dau tien:
- Kiem tra nao bat duoc (scoreboard / A1 / A2 / A3 / A4):
- Tren dang song: thoi diem, tin hieu sai, gia tri:
- Gia thuyet (dong RTL nao sai, vi sao):
- Xac nhan:

## Ban 2

- Dong LOI dau tien:
- Kiem tra nao bat duoc:
- Tren dang song:
- Gia thuyet:
- Xac nhan:

## Ban 3

- Dong LOI dau tien:
- Kiem tra nao bat duoc:
- Tren dang song:
- Gia thuyet:
- Xac nhan:

## Ban 4

- Dong LOI dau tien:
- Kiem tra nao bat duoc:
- Tren dang song:
- Gia thuyet:
- Xac nhan:

## Ban 5

- Dong LOI dau tien:
- Kiem tra nao bat duoc:
- Tren dang song:
- Gia thuyet:
- Xac nhan:
