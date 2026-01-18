O9106 (FACE MILLING MACRO - MITSUBISHI)
(======================================================)
(  FACE MILLING MACRO                                  )
(  Controller: Mitsubishi M70/M80/M800                 )
(  Author: VO HOANG LONG - Sanyuu Seiki                )
(  Date: 2026-01-18                                    )
(======================================================)
(                                                      )
(  CÁCH GỌI / HOW TO CALL:                            )
(  G65 P9106 X__ Y__ Z__ R__ W__ H__ D__ Q__ F__      )
(                                                      )
(  THAM SỐ / PARAMETERS:                              )
(  X = Góc trái dưới X / Lower-left corner X          )
(  Y = Góc trái dưới Y / Lower-left corner Y          )
(  Z = Độ sâu cắt / Cut depth (negative)              )
(  R = Mặt phẳng R / R plane (clearance)              )
(  W = Chiều rộng / Width (X direction)               )
(  H = Chiều cao / Height (Y direction)               )
(  D = Đường kính dao / Tool diameter                 )
(  Q = Bước xuống Z / Z step down (positive value)    )
(  F = Feedrate                                       )
(                                                      )
(  VÍ DỤ / EXAMPLE:                                   )
(  G65 P9106 X-50 Y-30 Z-1. R5. W100. H60. D50. Q0.5 F300)
(  -> Face 100x60mm, cắt 1mm, dao D50, step 0.5mm     )
(======================================================)

(KIỂM TRA THAM SỐ / CHECK PARAMETERS)
IF [#24 EQ #0] THEN #3000=1 (X MISSING)
IF [#25 EQ #0] THEN #3000=2 (Y MISSING)
IF [#26 EQ #0] THEN #3000=3 (Z MISSING)
IF [#18 EQ #0] THEN #3000=4 (R MISSING)
IF [#23 EQ #0] THEN #3000=5 (W MISSING)
IF [#11 EQ #0] THEN #3000=6 (H MISSING)
IF [#7 EQ #0] THEN #3000=7 (D MISSING)
IF [#17 EQ #0] THEN #17 = ABS[#26] (Q DEFAULT = FULL DEPTH)
IF [#9 EQ #0] THEN #3000=8 (F MISSING)

(GÁN BIẾN / ASSIGN VARIABLES)
#100 = #24          (Start X)
#101 = #25          (Start Y)
#102 = #26          (Z depth - negative)
#103 = #18          (R plane)
#104 = #23          (Width)
#105 = #11          (Height)
#106 = #7           (Tool diameter)
#107 = #17          (Z step)
#108 = #9           (Feedrate)

(TÍNH TOÁN / CALCULATIONS)
#110 = #106 / 2                     (Tool radius)
#111 = #106 * 0.7                   (Stepover = 70% tool dia)
#112 = FIX[#105 / #111] + 1         (Number of passes in Y)
#113 = #105 / #112                  (Actual Y stepover)

(TÍNH BIÊN GIA CÔNG / CALCULATE MACHINING BOUNDARIES)
#114 = #100 - #110                  (X start with overtravel)
#115 = #100 + #104 + #110           (X end with overtravel)
#116 = #101 + #110                  (Y start)
#117 = #101 + #105 - #110           (Y end)

(BẮT ĐẦU GIA CÔNG / START MACHINING)
G90 G17 G40 G49 G80
G00 X#114 Y#116                     (Move to start)
G00 Z#103                           (Move to R plane)

#120 = 0                            (Current Z depth)
#121 = ABS[#102]                    (Total depth positive)

(VÒNG LẶP Z / Z LOOP)
WHILE [#120 LT #121] DO 1
  #120 = #120 + #107                (Increment Z)
  IF [#120 GT #121] THEN #120 = #121 (Limit to final depth)
  #122 = -#120                      (Current Z negative)
  
  (DI CHUYỂN XUỐNG Z / MOVE TO Z)
  G00 X#114 Y#116
  G01 Z#122 F[#108/2]
  
  (ZIGZAG FACE MILLING)
  #130 = #116                       (Current Y)
  #131 = 1                          (Direction: 1=positive X, -1=negative X)
  
  WHILE [#130 LE #117] DO 2
    
    IF [#131 EQ 1] THEN (
      (CẮT TỪ TRÁI SANG PHẢI / LEFT TO RIGHT)
      G01 X#115 F#108
    )
    
    IF [#131 EQ -1] THEN (
      (CẮT TỪ PHẢI SANG TRÁI / RIGHT TO LEFT)
      G01 X#114 F#108
    )
    
    (DI CHUYỂN Y / STEP Y)
    #130 = #130 + #113
    IF [#130 GT #117] THEN #130 = #117
    
    IF [#130 LE #117] THEN (
      G01 Y#130 F#108
    )
    
    #131 = #131 * -1                (Reverse direction)
  END 2
  
END 1

(KẾT THÚC / END)
G00 Z#103                           (Retract to R plane)
G00 X#100 Y#101                     (Return to start corner)

M99
