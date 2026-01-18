O9107 (HELICAL BORE MACRO - MITSUBISHI)
(======================================================)
(  HELICAL BORE / CIRCULAR RAMPING MACRO               )
(  Controller: Mitsubishi M70/M80/M800                 )
(  Author: VO HOANG LONG - Sanyuu Seiki                )
(  Date: 2026-01-18                                    )
(======================================================)
(                                                      )
(  MÔ TẢ / DESCRIPTION:                               )
(  Mở rộng lỗ bằng cách ramping helical                )
(  Useful for boring holes larger than drill size     )
(  or when no suitable drill is available             )
(                                                      )
(  CÁCH GỌI / HOW TO CALL:                            )
(  G65 P9107 X__ Y__ Z__ R__ A__ D__ Q__ F__          )
(                                                      )
(  THAM SỐ / PARAMETERS:                              )
(  X = Tâm lỗ X / Hole center X                       )
(  Y = Tâm lỗ Y / Hole center Y                       )
(  Z = Độ sâu lỗ / Hole depth (negative)              )
(  R = Mặt phẳng R / R plane (clearance)              )
(  A = Đường kính lỗ / Hole diameter                  )
(  D = Đường kính dao / Tool diameter                 )
(  Q = Bước xuống mỗi vòng / Z step per revolution    )
(  F = Feedrate                                       )
(                                                      )
(  VÍ DỤ / EXAMPLE:                                   )
(  G65 P9107 X0 Y0 Z-20. R2. A25. D12. Q1. F150       )
(  -> Lỗ D25mm, sâu 20mm, dao D12, step 1mm/vòng      )
(======================================================)

(KIỂM TRA THAM SỐ / CHECK PARAMETERS)
IF [#24 EQ #0] THEN #3000=1 (X MISSING)
IF [#25 EQ #0] THEN #3000=2 (Y MISSING)
IF [#26 EQ #0] THEN #3000=3 (Z MISSING)
IF [#18 EQ #0] THEN #3000=4 (R MISSING)
IF [#1 EQ #0] THEN #3000=5 (A/HOLE DIA MISSING)
IF [#7 EQ #0] THEN #3000=6 (D/TOOL DIA MISSING)
IF [#17 EQ #0] THEN #17 = 1 (Q DEFAULT = 1mm/rev)
IF [#9 EQ #0] THEN #3000=7 (F MISSING)

(GÁN BIẾN / ASSIGN VARIABLES)
#100 = #24          (X center)
#101 = #25          (Y center)
#102 = #26          (Z depth - negative)
#103 = #18          (R plane)
#104 = #1           (Hole diameter)
#105 = #7           (Tool diameter)
#106 = #17          (Z step per revolution)
#107 = #9           (Feedrate)

(TÍNH TOÁN / CALCULATIONS)
#110 = #104 / 2                     (Hole radius)
#111 = #105 / 2                     (Tool radius)
#112 = #110 - #111                  (Helix radius)
#113 = ABS[#102]                    (Total depth positive)
#114 = FIX[#113 / #106] + 1         (Number of revolutions)

(KIỂM TRA / VALIDATION)
IF [#104 LT #105] THEN #3000=10 (HOLE SMALLER THAN TOOL)
IF [#104 LT [#105 * 1.2]] THEN #3000=11 (HOLE SHOULD BE > 1.2x TOOL)

(BẮT ĐẦU GIA CÔNG / START MACHINING)
G90 G17 G40 G49 G80
G00 X#100 Y#101                     (Move to center)
G00 Z#103                           (Move to R plane)

(DI CHUYỂN ĐẾN VỊ TRÍ BẮT ĐẦU HELIX / MOVE TO HELIX START)
G01 X[#100 + #112] F[#107/2]        (Move to helix radius)
G01 Z#103 F[#107/2]                 (Make sure at R plane)

(HELICAL RAMPING DOWN / XOẮN ỐC XUỐNG)
#120 = 0                            (Current depth)

WHILE [#120 LT #113] DO 1
  #121 = #120 + #106                (Target depth for this rev)
  IF [#121 GT #113] THEN #121 = #113
  #122 = -#121                      (Z negative)
  
  (HELICAL ARC - ONE REVOLUTION)
  G03 X[#100 + #112] Y#101 I-#112 J0 Z#122 F#107
  
  #120 = #121
END 1

(FINISH PASS AT BOTTOM / GIA CÔNG TINH ĐÁY)
G03 X[#100 + #112] Y#101 I-#112 J0 F#107

(TRỞ VỀ TÂM / RETURN TO CENTER)
G01 X#100 Y#101 F#107

(KẾT THÚC / END)
G00 Z#103                           (Retract to R plane)

M99
