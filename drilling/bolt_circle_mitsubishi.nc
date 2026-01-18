O9104 (BOLT CIRCLE DRILLING MACRO - MITSUBISHI)
(======================================================)
(  BOLT CIRCLE DRILLING MACRO                          )
(  Controller: Mitsubishi M70/M80/M800                 )
(  Author: VO HOANG LONG - Sanyuu Seiki                )
(  Date: 2026-01-18                                    )
(======================================================)
(                                                      )
(  CÁCH GỌI / HOW TO CALL:                            )
(  G65 P9104 X__ Y__ Z__ R__ A__ B__ H__ Q__ F__      )
(                                                      )
(  THAM SỐ / PARAMETERS:                              )
(  X = Tâm vòng tròn X / Circle center X              )
(  Y = Tâm vòng tròn Y / Circle center Y              )
(  Z = Độ sâu khoan / Drill depth (negative)          )
(  R = Mặt phẳng R / R plane (clearance)              )
(  A = Bán kính bolt circle / Bolt circle radius      )
(  B = Góc bắt đầu / Start angle (degrees)            )
(  H = Số lỗ / Number of holes                        )
(  Q = Bước khoan (peck) / Peck depth                 )
(  F = Feedrate                                       )
(                                                      )
(  VÍ DỤ / EXAMPLE:                                   )
(  G65 P9104 X0 Y0 Z-15. R2. A50. B0 H6 Q3. F100      )
(  -> 6 lỗ, R50, bắt đầu 0°, sâu 15mm, peck 3mm       )
(======================================================)

(KIỂM TRA THAM SỐ / CHECK PARAMETERS)
IF [#24 EQ #0] THEN #3000=1 (X MISSING)
IF [#25 EQ #0] THEN #3000=2 (Y MISSING)
IF [#26 EQ #0] THEN #3000=3 (Z MISSING)
IF [#18 EQ #0] THEN #3000=4 (R MISSING)
IF [#1 EQ #0] THEN #3000=5 (A/RADIUS MISSING)
IF [#2 EQ #0] THEN #2 = 0  (B DEFAULT = 0 DEGREES)
IF [#11 EQ #0] THEN #3000=6 (H/NUMBER OF HOLES MISSING)
IF [#17 EQ #0] THEN #17 = 0 (Q DEFAULT = 0, NO PECK)
IF [#9 EQ #0] THEN #3000=7 (F MISSING)

(GÁN BIẾN / ASSIGN VARIABLES)
#100 = #24          (X center)
#101 = #25          (Y center)
#102 = #26          (Z depth - negative)
#103 = #18          (R plane)
#104 = #1           (Bolt circle radius)
#105 = #2           (Start angle)
#106 = #11          (Number of holes)
#107 = #17          (Peck depth, 0 = no peck)
#108 = #9           (Feedrate)

(TÍNH TOÁN / CALCULATIONS)
#110 = 360 / #106                   (Angle between holes)

(BẮT ĐẦU GIA CÔNG / START MACHINING)
G90 G17 G40 G49 G80
G00 Z#103                           (Move to R plane)

(VÒNG LẶP KHOAN CÁC LỖ / DRILL HOLES LOOP)
#120 = 0                            (Hole counter)
#121 = #105                         (Current angle)

WHILE [#120 LT #106] DO 1
  
  (TÍNH TỌA ĐỘ LỖ / CALCULATE HOLE POSITION)
  #122 = #100 + [#104 * COS[#121]]  (X position)
  #123 = #101 + [#104 * SIN[#121]]  (Y position)
  
  (DI CHUYỂN ĐẾN VỊ TRÍ LỖ / MOVE TO HOLE POSITION)
  G00 X#122 Y#123
  G00 Z#103
  
  (KHOAN / DRILL)
  IF [#107 EQ 0] THEN (
    (KHOAN THƯỜNG / STANDARD DRILL - NO PECK)
    G01 Z#102 F#108
    G00 Z#103
  )
  
  IF [#107 GT 0] THEN (
    (KHOAN PECK / PECK DRILL)
    #130 = 0                        (Current depth)
    #131 = ABS[#102]                (Total depth positive)
    
    G00 Z#103                       (Start at R plane)
    
    WHILE [#130 LT #131] DO 2
      #130 = #130 + #107            (Increment depth)
      IF [#130 GT #131] THEN #130 = #131
      #132 = -#130                  (Current Z negative)
      
      G01 Z#132 F#108               (Drill to depth)
      G00 Z#103                     (Retract to R)
    END 2
  )
  
  (LỖ TIẾP THEO / NEXT HOLE)
  #120 = #120 + 1
  #121 = #121 + #110
  
END 1

(KẾT THÚC / END)
G00 Z#103                           (Retract to R plane)
G00 X#100 Y#101                     (Return to center)

M99
