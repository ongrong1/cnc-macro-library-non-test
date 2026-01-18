O9105 (GRID DRILLING MACRO - MITSUBISHI)
(======================================================)
(  GRID PATTERN DRILLING MACRO                         )
(  Controller: Mitsubishi M70/M80/M800                 )
(  Author: VO HOANG LONG - Sanyuu Seiki                )
(  Date: 2026-01-18                                    )
(======================================================)
(                                                      )
(  CÁCH GỌI / HOW TO CALL:                            )
(  G65 P9105 X__ Y__ Z__ R__ I__ J__ U__ V__ Q__ F__  )
(                                                      )
(  THAM SỐ / PARAMETERS:                              )
(  X = Góc trái dưới X / Lower-left corner X          )
(  Y = Góc trái dưới Y / Lower-left corner Y          )
(  Z = Độ sâu khoan / Drill depth (negative)          )
(  R = Mặt phẳng R / R plane (clearance)              )
(  I = Khoảng cách X / X spacing                      )
(  J = Khoảng cách Y / Y spacing                      )
(  U = Số cột / Number of columns (X direction)       )
(  V = Số hàng / Number of rows (Y direction)         )
(  Q = Bước khoan (peck) / Peck depth (0=no peck)     )
(  F = Feedrate                                       )
(                                                      )
(  VÍ DỤ / EXAMPLE:                                   )
(  G65 P9105 X10 Y10 Z-15. R2. I20. J25. U5 V4 Q3. F100)
(  -> Grid 5x4 (20 lỗ), spacing 20x25mm, sâu 15mm     )
(======================================================)

(KIỂM TRA THAM SỐ / CHECK PARAMETERS)
IF [#24 EQ #0] THEN #3000=1 (X MISSING)
IF [#25 EQ #0] THEN #3000=2 (Y MISSING)
IF [#26 EQ #0] THEN #3000=3 (Z MISSING)
IF [#18 EQ #0] THEN #3000=4 (R MISSING)
IF [#4 EQ #0] THEN #3000=5 (I/X SPACING MISSING)
IF [#5 EQ #0] THEN #3000=6 (J/Y SPACING MISSING)
IF [#21 EQ #0] THEN #3000=7 (U/COLUMNS MISSING)
IF [#22 EQ #0] THEN #3000=8 (V/ROWS MISSING)
IF [#17 EQ #0] THEN #17 = 0 (Q DEFAULT = 0, NO PECK)
IF [#9 EQ #0] THEN #3000=9 (F MISSING)

(GÁN BIẾN / ASSIGN VARIABLES)
#100 = #24          (Start X)
#101 = #25          (Start Y)
#102 = #26          (Z depth - negative)
#103 = #18          (R plane)
#104 = #4           (X spacing)
#105 = #5           (Y spacing)
#106 = #21          (Number of columns)
#107 = #22          (Number of rows)
#108 = #17          (Peck depth, 0 = no peck)
#109 = #9           (Feedrate)

(BẮT ĐẦU GIA CÔNG / START MACHINING)
G90 G17 G40 G49 G80
G00 Z#103                           (Move to R plane)

(VÒNG LẶP KHOAN GRID / GRID DRILLING LOOP)
#120 = 0                            (Row counter)
#121 = 1                            (X direction: 1=positive, -1=negative)

WHILE [#120 LT #107] DO 1
  
  (TÍNH TỌA ĐỘ Y CHO HÀNG NÀY / CALCULATE Y FOR THIS ROW)
  #130 = #101 + [#120 * #105]       (Current Y)
  
  (VÒNG LẶP CỘT / COLUMN LOOP)
  #122 = 0                          (Column counter)
  
  WHILE [#122 LT #106] DO 2
    
    (TÍNH TỌA ĐỘ X / CALCULATE X POSITION)
    (ZIGZAG: Hàng chẵn đi từ trái->phải, hàng lẻ đi từ phải->trái)
    IF [#121 EQ 1] THEN (
      #131 = #100 + [#122 * #104]   (Left to right)
    )
    IF [#121 EQ -1] THEN (
      #131 = #100 + [[#106 - 1 - #122] * #104]  (Right to left)
    )
    
    (DI CHUYỂN ĐẾN VỊ TRÍ LỖ / MOVE TO HOLE POSITION)
    G00 X#131 Y#130
    G00 Z#103
    
    (KHOAN / DRILL)
    IF [#108 EQ 0] THEN (
      (KHOAN THƯỜNG / STANDARD DRILL - NO PECK)
      G01 Z#102 F#109
      G00 Z#103
    )
    
    IF [#108 GT 0] THEN (
      (KHOAN PECK / PECK DRILL)
      #140 = 0                      (Current depth)
      #141 = ABS[#102]              (Total depth positive)
      
      G00 Z#103                     (Start at R plane)
      
      WHILE [#140 LT #141] DO 3
        #140 = #140 + #108          (Increment depth)
        IF [#140 GT #141] THEN #140 = #141
        #142 = -#140                (Current Z negative)
        
        G01 Z#142 F#109             (Drill to depth)
        G00 Z#103                   (Retract to R)
      END 3
    )
    
    #122 = #122 + 1                 (Next column)
  END 2
  
  (HÀNG TIẾP THEO / NEXT ROW)
  #120 = #120 + 1
  #121 = #121 * -1                  (Reverse X direction for zigzag)
  
END 1

(KẾT THÚC / END)
G00 Z#103                           (Retract to R plane)
G00 X#100 Y#101                     (Return to start)

M99
