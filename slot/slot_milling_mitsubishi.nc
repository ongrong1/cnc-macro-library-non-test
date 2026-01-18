O9108 (SLOT MILLING MACRO - MITSUBISHI)
(======================================================)
(  SLOT MILLING MACRO (NAGAANA / 長穴)                  )
(  Controller: Mitsubishi M70/M80/M800                 )
(  Author: VO HOANG LONG - Sanyuu Seiki                )
(  Date: 2026-01-18                                    )
(======================================================)
(                                                      )
(  MÔ TẢ / DESCRIPTION:                               )
(  Phay rãnh (slot) với 2 đầu bán nguyệt              )
(  Slot with semicircular ends                         )
(                                                      )
(  CÁCH GỌI / HOW TO CALL:                            )
(  G65 P9108 X__ Y__ Z__ R__ W__ H__ D__ Q__ F__ A__  )
(                                                      )
(  THAM SỐ / PARAMETERS:                              )
(  X = Tâm slot X / Slot center X                     )
(  Y = Tâm slot Y / Slot center Y                     )
(  Z = Độ sâu / Depth (negative)                      )
(  R = Mặt phẳng R / R plane (clearance)              )
(  W = Chiều dài tổng / Total length (center to center + width) )
(  H = Chiều rộng slot / Slot width                   )
(  D = Đường kính dao / Tool diameter                 )
(  Q = Bước xuống Z / Z step down (positive value)    )
(  F = Feedrate                                       )
(  A = Góc xoay / Rotation angle (degrees, 0=X axis)  )
(                                                      )
(  VÍ DỤ / EXAMPLE:                                   )
(  G65 P9108 X0 Y0 Z-5. R2. W40. H12. D8. Q2. F200 A0 )
(  -> Slot 40x12mm, sâu 5mm, dao D8, ngang (0°)       )
(======================================================)

(KIỂM TRA THAM SỐ / CHECK PARAMETERS)
IF [#24 EQ #0] THEN #3000=1 (X MISSING)
IF [#25 EQ #0] THEN #3000=2 (Y MISSING)
IF [#26 EQ #0] THEN #3000=3 (Z MISSING)
IF [#18 EQ #0] THEN #3000=4 (R MISSING)
IF [#23 EQ #0] THEN #3000=5 (W/LENGTH MISSING)
IF [#11 EQ #0] THEN #3000=6 (H/WIDTH MISSING)
IF [#7 EQ #0] THEN #3000=7 (D/TOOL DIA MISSING)
IF [#17 EQ #0] THEN #17 = ABS[#26] (Q DEFAULT = FULL DEPTH)
IF [#9 EQ #0] THEN #3000=8 (F MISSING)
IF [#1 EQ #0] THEN #1 = 0  (A DEFAULT = 0 DEGREES)

(GÁN BIẾN / ASSIGN VARIABLES)
#100 = #24          (Center X)
#101 = #25          (Center Y)
#102 = #26          (Z depth - negative)
#103 = #18          (R plane)
#104 = #23          (Total length)
#105 = #11          (Slot width)
#106 = #7           (Tool diameter)
#107 = #17          (Z step)
#108 = #9           (Feedrate)
#109 = #1           (Rotation angle)

(TÍNH TOÁN / CALCULATIONS)
#110 = #106 / 2                     (Tool radius)
#111 = #105 / 2                     (Slot half-width)
#112 = [#104 - #105] / 2            (Half-length from center to arc center)
#113 = #111 - #110                  (Offset for tool path)

(KIỂM TRA / VALIDATION)
IF [#105 LT #106] THEN #3000=10 (SLOT WIDTH < TOOL DIA)
IF [#104 LT #105] THEN #3000=11 (LENGTH < WIDTH)

(TÍNH TỌA ĐỘ CÁC ĐIỂM - CHƯA XOAY / CALCULATE POINTS - BEFORE ROTATION)
(Point 1: Left arc center)
#120 = -#112
#121 = 0
(Point 2: Right arc center)
#122 = #112
#123 = 0

(XOAY TỌA ĐỘ / ROTATE COORDINATES)
#130 = #120 * COS[#109] - #121 * SIN[#109] + #100  (Left center X)
#131 = #120 * SIN[#109] + #121 * COS[#109] + #101  (Left center Y)
#132 = #122 * COS[#109] - #123 * SIN[#109] + #100  (Right center X)
#133 = #122 * SIN[#109] + #123 * COS[#109] + #101  (Right center Y)

(BẮT ĐẦU GIA CÔNG / START MACHINING)
G90 G17 G40 G49 G80
G00 X#100 Y#101                     (Move to center)
G00 Z#103                           (Move to R plane)

#140 = 0                            (Current Z depth)
#141 = ABS[#102]                    (Total depth positive)

(VÒNG LẶP Z / Z LOOP)
WHILE [#140 LT #141] DO 1
  #140 = #140 + #107                (Increment Z)
  IF [#140 GT #141] THEN #140 = #141
  #142 = -#140                      (Current Z negative)
  
  (DI CHUYỂN ĐẾN VỊ TRÍ BẮT ĐẦU / MOVE TO START)
  G00 X#130 Y#131
  G01 Z#142 F[#108/2]               (Plunge)
  
  (CẮT SLOT OUTLINE / CUT SLOT PERIMETER)
  (Từ left center -> đi vòng -> trở về)
  
  (ARC LEFT SIDE - G03 CCW)
  #150 = -#113 * SIN[#109]          (Arc start offset X)
  #151 = #113 * COS[#109]           (Arc start offset Y)
  
  G01 X[#130 + #150] Y[#131 + #151] F#108  (Move to arc start)
  G03 X[#130 - #150] Y[#131 - #151] R#113 F#108  (Left arc)
  
  (LINE TO RIGHT CENTER)
  G01 X[#132 - #150] Y[#133 - #151] F#108
  
  (ARC RIGHT SIDE - G03 CCW)
  G03 X[#132 + #150] Y[#133 + #151] R#113 F#108  (Right arc)
  
  (LINE BACK TO LEFT)
  G01 X[#130 + #150] Y[#131 + #151] F#108
  
END 1

(KẾT THÚC / END)
G00 Z#103                           (Retract to R plane)
G00 X#100 Y#101                     (Return to center)

M99
