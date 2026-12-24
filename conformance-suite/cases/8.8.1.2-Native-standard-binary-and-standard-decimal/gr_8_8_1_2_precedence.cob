*>--- conformance-case
*> id: gr_8_8_1_2_precedence
*> rules: [GR-8.8.1.2-1, GR-8.8.1.2-3, 2014-GR-8.8.1.1-1, 2014-GR-8.8.1.1-3, 2002-GR-8.8.1.1-1, 2002-GR-8.8.1.1-3]
*> accept: {from: 2002}
*> requires: [A.3-22, A.3-23]
*> source-format: free
*> portable: unverified
*>---
      *> 2023:8.8.1.2 1) and 3) (2014:8.8.1.1; 2002:8.8.1.1): unary plus and minus, exponentiation, multiplication and division, addition
      *> and subtraction, in that order; operations of the same level from left to right; the parentheses first, the innermost
      *> first. The unary sign binds before exponentiation: - A ** 2 is (- A) ** 2.
IDENTIFICATION DIVISION.
PROGRAM-ID. GR8812PR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC S9(4) VALUE 2.
01 B PIC S9(4) COMP VALUE 3.
01 C PIC S9(4) PACKED-DECIMAL VALUE 10.
01 Z PIC S9(4) VALUE 0.
01 F FLOAT-LONG VALUE 3.
01 H PIC S9V9 VALUE 0.5.
01 R PIC S9(6)V9(6) SIGN LEADING SEPARATE.
01 T.
 02 E PIC 9(3) OCCURS 5.
PROCEDURE DIVISION.
 COMPUTE R = - A ** 2 DISPLAY "1 " R
 COMPUTE R = A ** B ** 2 DISPLAY "2 " R
 COMPUTE R = A ** (B ** 2) DISPLAY "3 " R
 COMPUTE R = 0 - A ** 2 DISPLAY "4 " R
 COMPUTE R = 2 ** - 1 DISPLAY "5 " R
 COMPUTE R = C / 4 * 2 DISPLAY "6 " R
 COMPUTE R = C / (4 * 2) DISPLAY "7 " R
 COMPUTE R = C - 3 - 2 DISPLAY "8 " R
 COMPUTE R = C - (3 - 2) DISPLAY "9 " R
 COMPUTE R = C - 3 + 2 DISPLAY "10 " R
 COMPUTE R = C * - A ** B DISPLAY "11 " R
 COMPUTE R = - A * - B DISPLAY "12 " R
 COMPUTE R = - (A + B) * 2 DISPLAY "13 " R
 COMPUTE R = A + B * C ** 2 / 4 DISPLAY "14 " R
 COMPUTE R = (((A + B)) * (C - (A - B))) DISPLAY "15 " R
 COMPUTE R = - 2 ** B DISPLAY "16 " R
 COMPUTE R = A ** 0 DISPLAY "17 " R
 COMPUTE R = - A ** 0 DISPLAY "18 " R
 COMPUTE R = (- A) ** B DISPLAY "19 " R
 COMPUTE R = (- A) ** (- B) DISPLAY "20 " R
 COMPUTE R = 9 ** H DISPLAY "21 " R
 COMPUTE R = 16 ** 0.25 DISPLAY "22 " R
 COMPUTE R = - A ** F DISPLAY "23 " R
 COMPUTE R = C - - A DISPLAY "24 " R
 COMPUTE R = C + + A DISPLAY "25 " R
 COMPUTE R = C / 8 / 5 DISPLAY "26 " R
 COMPUTE R = 8 / A ** B DISPLAY "27 " R
 COMPUTE R = 100 - C ** 2 + C ** A DISPLAY "28 " R
 COMPUTE R = (1 + 1) ** (1 + 1) ** (1 + 1) DISPLAY "29 " R
 COMPUTE R = + A - + B DISPLAY "30 " R
 COMPUTE R = Z ** 2 DISPLAY "31 " R
 COMPUTE R = Z ** 0.5 DISPLAY "32 " R
 COMPUTE R = ZERO + A DISPLAY "33 " R
 COMPUTE R = A ** ZERO DISPLAY "34 " R
 STOP RUN.
