O9101 (CIRCULAR POCKET MACRO - MITSUBISHI)
(======================================================)
(  CIRCULAR POCKET MILLING MACRO                       )
(  Controller: Mitsubishi M70/M80/M800                 )
(  Author: VO HOANG LONG - Sanyuu Seiki                )
(  Date: 2026-01-18                                    )
(======================================================)
(                                                      )
(  CÁCH GỌI / HOW TO CALL:                            )
(  G65 P9101 X__ Y__ Z__ R__ A__ D__ Q__ F__          )
(                                                      )
(  THAM SỐ / PARAMETERS:                              )
(  X = Tâm pocket X / Pocket center X                 )
(  Y = Tâm pocket Y / Pocket center Y                 )
(  Z = Độ sâu pocket / Pocket depth (negative)        )
(  R = Mặt phẳng R / R plane (clearance)              )
(  A = Đường kính pocket / Pocket diameter            )
(  D = Đường kính dao / Tool diameter                 )
(  Q = Bước xuống Z / Z step down (positive value)    )
(  F = Feedrate                                       )
(                                                      )
(  VÍ DỤ / EXAMPLE:                                   )
(  G65 P9101 X0 Y0 Z-10. R2. A50. D10. Q2. F200       )
(  -> Pocket D50mm, sâu 10mm, dao D10, step 2mm       )
(======================================================)

(KIỂM TRA THAM SỐ / CHECK PARAMETERS)
IF [#24 EQ #0] THEN #3000=1 (X MISSING)
IF [#25 EQ #0] THEN #3000=2 (Y MISSING)
IF [#26 EQ #0] THEN #3000=3 (Z MISSING)
IF [#18 EQ #0] THEN #3000=4 (R MISSING)
IF [#1 EQ #0] THEN #3000=5 (A/POCKET DIA MISSING)
IF [#7 EQ #0] THEN #3000=6 (D/TOOL DIA MISSING)
IF [#17 EQ #0] THEN #3000=7 (Q MISSING)
IF [#9 EQ #0] THEN #3000=8 (F MISSING)

(GÁN BIẾN / ASSIGN VARIABLES)
#100 = #24          (X center)
#101 = #25          (Y center)
#102 = #26          (Z depth - negative)
#103 = #18          (R plane)
#104 = #1           (Pocket diameter)
#105 = #7           (Tool diameter)
#106 = #17          (Z step)
#107 = #9           (Feedrate)

(TÍNH TOÁN / CALCULATIONS)
#110 = #104 / 2                     (Pocket radius)
#111 = #105 / 2                     (Tool radius)
#112 = #110 - #111                  (Max cut radius)
#113 = #105 * 0.7                   (Stepover = 70% tool dia)
#114 = FIX[#112 / #113] + 1         (Number of passes)
#115 = #112 / #114                  (Actual stepover)

(KIỂM TRA KÍCH THƯỚC / CHECK SIZE)
IF [#104 LT #105] THEN #3000=10 (POCKET TOO SMALL)
IF [#104 LT [#105 * 1.5]] THEN #3000=11 (POCKET SHOULD BE > 1.5x TOOL DIA)

(BẮT ĐẦU GIA CÔNG / START MACHINING)
G90 G17 G40 G49 G80
G00 X#100 Y#101                     (Move to center)
G00 Z#103                           (Move to R plane)

#120 = 0                            (Current Z depth)
#121 = ABS[#102]                    (Total depth positive)

(VÒNG LẶP Z / Z LOOP)
WHILE [#120 LT #121] DO 1
  #120 = #120 + #106                (Increment Z)
  IF [#120 GT #121] THEN #120 = #121 (Limit to final depth)
  #122 = -#120                      (Current Z negative)
  
  (DI CHUYỂN XUỐNG Z / PLUNGE TO Z AT CENTER)
  G00 X#100 Y#101
  G01 Z#122 F[#107/2]               (Plunge at half feed)
  
  (SPIRAL OUTWARD / XOẮN ỐC RA NGOÀI)
  #130 = #115                       (Start radius = stepover)
  
  WHILE [#130 LE #112] DO 2
    (DI CHUYỂN ĐẾN BÁN KÍNH MỚI / MOVE TO NEW RADIUS)
    G01 X[#100 + #130] F#107
    
    (CẮT VÒNG TRÒN / CUT CIRCLE)
    G03 X[#100 + #130] Y#101 I-#130 J0 F#107
    
    #130 = #130 + #115              (Next radius)
  END 2
  
  (GIA CÔNG BIÊN CUỐI / FINAL PERIMETER)
  G01 X[#100 + #112] F#107
  G03 X[#100 + #112] Y#101 I-#112 J0 F#107
  
  (TRỞ VỀ TÂM / RETURN TO CENTER)
  G01 X#100 Y#101 F#107
  
END 1

(KẾT THÚC / END)
G00 Z#103                           (Retract to R plane)
G00 X#100 Y#101                     (Return to center)

M99
