O9102 (INTERNAL THREAD MILLING MACRO - MITSUBISHI)
(======================================================)
(  INTERNAL THREAD MILLING MACRO                       )
(  Controller: Mitsubishi M70/M80/M800                 )
(  Author: VO HOANG LONG - Sanyuu Seiki                )
(  Date: 2026-01-18                                    )
(======================================================)
(                                                      )
(  CÁCH GỌI / HOW TO CALL:                            )
(  G65 P9102 X__ Y__ Z__ R__ A__ D__ K__ Q__ F__ M__  )
(                                                      )
(  THAM SỐ / PARAMETERS:                              )
(  X = Tâm lỗ X / Hole center X                       )
(  Y = Tâm lỗ Y / Hole center Y                       )
(  Z = Độ sâu ren / Thread depth (negative)           )
(  R = Mặt phẳng R / R plane (clearance)              )
(  A = Đường kính ren / Thread major diameter         )
(  D = Đường kính dao / Thread mill diameter          )
(  K = Bước ren / Thread pitch (mm)                   )
(  Q = Số vòng cắt / Number of passes (1-3)           )
(  F = Feedrate                                       )
(  M = Hướng: 1=CW(Right), 2=CCW(Left) / Direction    )
(                                                      )
(  VÍ DỤ / EXAMPLE:                                   )
(  G65 P9102 X0 Y0 Z-15. R2. A20. D16. K2.5 Q1 F100 M1)
(  -> M20x2.5 thread, depth 15mm, right-hand          )
(======================================================)

(KIỂM TRA THAM SỐ / CHECK PARAMETERS)
IF [#24 EQ #0] THEN #3000=1 (X MISSING)
IF [#25 EQ #0] THEN #3000=2 (Y MISSING)
IF [#26 EQ #0] THEN #3000=3 (Z MISSING)
IF [#18 EQ #0] THEN #3000=4 (R MISSING)
IF [#1 EQ #0] THEN #3000=5 (A/THREAD DIA MISSING)
IF [#7 EQ #0] THEN #3000=6 (D/TOOL DIA MISSING)
IF [#6 EQ #0] THEN #3000=7 (K/PITCH MISSING)
IF [#17 EQ #0] THEN #17 = 1 (Q DEFAULT = 1 PASS)
IF [#9 EQ #0] THEN #3000=8 (F MISSING)
IF [#13 EQ #0] THEN #13 = 1 (M DEFAULT = RIGHT HAND)

(GÁN BIẾN / ASSIGN VARIABLES)
#100 = #24          (X center)
#101 = #25          (Y center)
#102 = #26          (Z depth - negative)
#103 = #18          (R plane)
#104 = #1           (Thread major diameter)
#105 = #7           (Tool diameter)
#106 = #6           (Pitch)
#107 = #17          (Number of passes)
#108 = #9           (Feedrate)
#109 = #13          (Direction: 1=Right, 2=Left)

(TÍNH TOÁN / CALCULATIONS)
#110 = #104 / 2                     (Thread radius)
#111 = #105 / 2                     (Tool radius)
#112 = #110 - #111                  (Helix radius = thread radius - tool radius)
#113 = ABS[#102]                    (Thread depth positive)
#114 = FIX[#113 / #106]             (Number of full threads)
#115 = #106 / 4                     (Lead-in/out = 1/4 pitch)

(KIỂM TRA / VALIDATION)
IF [#112 LE 0] THEN #3000=10 (TOOL TOO LARGE)
IF [#104 LT [#105 + 2]] THEN #3000=11 (HOLE TOO SMALL FOR TOOL)

(BẮT ĐẦU GIA CÔNG / START MACHINING)
G90 G17 G40 G49 G80
G00 X#100 Y#101                     (Move to center)
G00 Z#103                           (Move to R plane)

(VÒNG LẶP SỐ LẦN CẮT / PASS LOOP)
#120 = 1                            (Pass counter)

WHILE [#120 LE #107] DO 1
  
  (TÍNH BÁN KÍNH CHO PASS NÀY / CALCULATE RADIUS FOR THIS PASS)
  #121 = #112 * #120 / #107         (Progressive radius)
  
  (DI CHUYỂN ĐẾN VỊ TRÍ BẮT ĐẦU / MOVE TO START POSITION)
  (Bắt đầu từ dưới đáy lỗ và đi lên / Start from bottom, go up)
  G00 X#100 Y#101
  G00 Z[#102 - #115]                (Go to bottom + lead-in)
  
  (DI CHUYỂN ĐẾN BÁN KÍNH CẮT / MOVE TO CUTTING RADIUS)
  (Tiếp cận theo đường cung / Arc approach)
  G01 X[#100 + #121] F[#108/2]
  
  (CẮT REN - HELICAL INTERPOLATION / THREAD CUTTING)
  (Hướng cắt phụ thuộc vào ren phải/trái / Direction depends on thread hand)
  
  IF [#109 EQ 1] THEN (
    (RIGHT HAND THREAD - G03 going UP)
    #122 = #102 - #115              (Start Z)
    #123 = #103 + #115              (End Z)
    
    WHILE [#122 LT #123] DO 2
      #124 = #122 + #106            (Next Z = current + pitch)
      IF [#124 GT #123] THEN #124 = #123
      
      G03 X[#100 + #121] Y#101 I-#121 J0 Z#124 F#108
      
      #122 = #124
    END 2
  )
  
  IF [#109 EQ 2] THEN (
    (LEFT HAND THREAD - G02 going UP)
    #122 = #102 - #115              (Start Z)
    #123 = #103 + #115              (End Z)
    
    WHILE [#122 LT #123] DO 2
      #124 = #122 + #106            (Next Z = current + pitch)
      IF [#124 GT #123] THEN #124 = #123
      
      G02 X[#100 + #121] Y#101 I-#121 J0 Z#124 F#108
      
      #122 = #124
    END 2
  )
  
  (RÚT DAO RA / RETRACT)
  G01 X#100 Y#101 F[#108/2]
  G00 Z#103
  
  #120 = #120 + 1                   (Next pass)
END 1

(KẾT THÚC / END)
G00 Z#103                           (Retract to R plane)
G00 X#100 Y#101                     (Return to center)

M99
