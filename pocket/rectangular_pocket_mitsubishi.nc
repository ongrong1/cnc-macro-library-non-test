O9100 (RECTANGULAR POCKET MACRO - MITSUBISHI)
(======================================================)
(  RECTANGULAR POCKET MILLING MACRO                    )
(  Controller: Mitsubishi M70/M80/M800                 )
(  Author: VO HOANG LONG - Sanyuu Seiki                )
(  Date: 2026-01-18                                    )
(======================================================)
(                                                      )
(  CÁCH GỌI / HOW TO CALL:                            )
(  G65 P9100 X__ Y__ Z__ R__ W__ H__ D__ Q__ F__      )
(                                                      )
(  THAM SỐ / PARAMETERS:                              )
(  X = Tâm pocket X / Pocket center X                 )
(  Y = Tâm pocket Y / Pocket center Y                 )
(  Z = Độ sâu pocket / Pocket depth (negative)        )
(  R = Mặt phẳng R / R plane (clearance)              )
(  W = Chiều rộng / Width (X direction)               )
(  H = Chiều cao / Height (Y direction)               )
(  D = Đường kính dao / Tool diameter                 )
(  Q = Bước xuống Z / Z step down (positive value)    )
(  F = Feedrate                                       )
(                                                      )
(  VÍ DỤ / EXAMPLE:                                   )
(  G65 P9100 X0 Y0 Z-10. R2. W100. H60. D20. Q2. F200 )
(  -> Pocket 100x60mm, sâu 10mm, dao D20, step 2mm    )
(======================================================)

(KIỂM TRA THAM SỐ / CHECK PARAMETERS)
IF [#24 EQ #0] THEN #3000=1 (X MISSING)
IF [#25 EQ #0] THEN #3000=2 (Y MISSING)
IF [#26 EQ #0] THEN #3000=3 (Z MISSING)
IF [#18 EQ #0] THEN #3000=4 (R MISSING)
IF [#23 EQ #0] THEN #3000=5 (W MISSING)
IF [#11 EQ #0] THEN #3000=6 (H MISSING)
IF [#7 EQ #0] THEN #3000=7 (D MISSING)
IF [#17 EQ #0] THEN #3000=8 (Q MISSING)
IF [#9 EQ #0] THEN #3000=9 (F MISSING)

(GÁN BIẾN / ASSIGN VARIABLES)
#100 = #24          (X center)
#101 = #25          (Y center)
#102 = #26          (Z depth - negative)
#103 = #18          (R plane)
#104 = #23          (Width)
#105 = #11          (Height)
#106 = #7           (Tool diameter)
#107 = #17          (Z step)
#108 = #9           (Feedrate)

(TÍNH TOÁN / CALCULATIONS)
#110 = #106 / 2                     (Tool radius)
#111 = #104 / 2 - #110              (X travel from center)
#112 = #105 / 2 - #110              (Y travel from center)
#113 = #106 * 0.7                   (Stepover = 70% tool dia)
#114 = FIX[#112 / #113] + 1         (Number of Y passes)
#115 = #112 / #114                  (Actual Y stepover)

(KIỂM TRA KÍCH THƯỚC / CHECK SIZE)
IF [#104 LT #106] THEN #3000=10 (WIDTH TOO SMALL)
IF [#105 LT #106] THEN #3000=11 (HEIGHT TOO SMALL)

(BẮT ĐẦU GIA CÔNG / START MACHINING)
G90 G17 G40 G49 G80
G00 X#100 Y#101                     (Move to center)
G00 Z#103                           (Move to R plane)

#120 = 0                            (Current Z depth)
#121 = ABS[#102]                    (Total depth positive)

(VÒNG LẶP Z / Z LOOP)
WHILE [#120 LT #121] DO 1
  #120 = #120 + #107                (Increment Z)
  IF [#120 GT #121] THEN #120 = #121 (Limit to final depth)
  #122 = -#120                      (Current Z negative)
  
  (DI CHUYỂN XUỐNG Z / PLUNGE TO Z)
  G01 Z#122 F[#108/2]               (Plunge at half feed)
  
  (ZIGZAG POCKET / ZIGZAG PATTERN)
  #130 = 0                          (Y offset counter)
  #131 = 1                          (Direction: 1=positive, -1=negative)
  
  WHILE [#130 LE #112] DO 2
    #132 = #100 - #111              (X start)
    #133 = #100 + #111              (X end)
    #134 = #101 + [#130 * #131]     (Current Y)
    
    (CẮT THEO HƯỚNG X / CUT ALONG X)
    G01 Y#134 F#108
    IF [#131 EQ 1] THEN G01 X#133 F#108
    IF [#131 EQ -1] THEN G01 X#132 F#108
    
    (CẮT PHÍA ÂM Y / CUT NEGATIVE Y SIDE)
    IF [#130 GT 0] THEN (
      #135 = #101 - [#130 * #131]
      G01 Y#135 F#108
      IF [#131 EQ 1] THEN G01 X#132 F#108
      IF [#131 EQ -1] THEN G01 X#133 F#108
    )
    
    #130 = #130 + #115              (Next Y offset)
    #131 = #131 * -1                (Reverse direction)
  END 2
  
  (GIA CÔNG BIÊN / FINISH PERIMETER)
  G01 X[#100 - #111] Y[#101 - #112] F#108
  G01 X[#100 + #111]
  G01 Y[#101 + #112]
  G01 X[#100 - #111]
  G01 Y[#101 - #112]
  
END 1

(KẾT THÚC / END)
G00 Z#103                           (Retract to R plane)
G00 X#100 Y#101                     (Return to center)

M99
