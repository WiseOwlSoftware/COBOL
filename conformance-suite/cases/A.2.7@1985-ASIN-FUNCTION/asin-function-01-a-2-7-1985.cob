      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_f32_04
      *> rules: [1989-AR-A.2.7.3-1]
      *> accept: [85]
      *>---
      *> §1989:A.2.7.3 AR1 - argument-1 of ASIN is class numeric: a
      *> numeric data item, a numeric literal and an arithmetic
      *> expression are each accepted, and the value is the arcsine
      *> (§1989:A.2.7.4 RV1, in [-pi/2, +pi/2]). ROUNDED to four.
      *> Line 1: ASIN (W-NEG), W-NEG = -1: -pi/2 = -1.570796 -> -1.5708.
      *> Line 2: ASIN (0.5): pi/6 = 0.523598... -> 0.5236.
      *> Line 3: ASIN (0 - W-NEG) = ASIN (1): pi/2 -> 1.5708.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3204.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-NEG  PIC S9     VALUE -1.
       01 W-R    PIC -9.9999.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE W-R ROUNDED = FUNCTION ASIN (W-NEG).
           DISPLAY "ASIN(-1)=" W-R.
           COMPUTE W-R ROUNDED = FUNCTION ASIN (0.5).
           DISPLAY "ASIN(0.5)=" W-R.
           COMPUTE W-R ROUNDED = FUNCTION ASIN (0 - W-NEG).
           DISPLAY "ASIN(0+1)=" W-R.
           EXIT PROGRAM.
       END PROGRAM G85F3204.
      *>--- test
      *> id: g85_bf38_01
      *> rules: [1989-FMT-A.2.7.2, 1989-AR-A.2.7.3-2]
      *> accept: [85]
      *>---
      *> §1989:A.2.7.2 - FUNCTION ASIN ( argument-1 ) is accepted with an
      *> identifier, a literal and an arithmetic expression as argument-1
      *> (§1989:A.2.2 permits each); a compiler refusing the form fails.
      *> §1989:A.2.7.3 AR2 - the argument values -1 and +1 (the closed
      *> bounds of the domain) and values inside it are legal and yield
      *> the arcsine, -pi/2 and +pi/2 at the bounds: a compiler that treats
      *> a bound as outside the domain, or returns a wrong value, fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3801.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A-NEG1      PIC S9      VALUE -1.
       01  A-POS1      PIC S9      VALUE +1.
       01  A-HALF      PIC S9V9    VALUE +0.5.
       01  R           PIC S9V9(6).
       01  E           PIC -9.9(6).
       PROCEDURE DIVISION.
       P-MAIN.
           COMPUTE R ROUNDED = FUNCTION ASIN (A-NEG1).
           MOVE R TO E.
           DISPLAY "ASIN(-1)   " E.
           COMPUTE R ROUNDED = FUNCTION ASIN (A-POS1).
           MOVE R TO E.
           DISPLAY "ASIN(+1)   " E.
           COMPUTE R ROUNDED = FUNCTION ASIN (0).
           MOVE R TO E.
           DISPLAY "ASIN(0)    " E.
           COMPUTE R ROUNDED = FUNCTION ASIN (A-HALF).
           MOVE R TO E.
           DISPLAY "ASIN(0.5)  " E.
           COMPUTE R ROUNDED = FUNCTION ASIN (A-HALF - 1).
           MOVE R TO E.
           DISPLAY "ASIN(-0.5) " E.
           EXIT PROGRAM.
       END PROGRAM G85BF3801.
      *>--- test
      *> id: 1989-GR-A_2_7_1-p1
      *> rules: [1989-GR-A.2.7.1-p1]
      *> accept: [85]
      *>---
      *> §1989:A.2.7.1 p1 (CODASYL COBOL JOURNAL OF DEVELOPMENT 1970).
      *> An output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-20.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> s-20 probe asin-85: ASIN value; type numeric (arithmetic use; INTEGER(...) as integer argument is the control)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PASIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(8)V9(6).
       01 I PIC S9(9).
       01 N PIC S9(9).
       01 X PIC X(30).
       01 A1 PIC A(3) VALUE "ABC".
       01 A2 PIC A(3) VALUE "ABD".
       01 OK PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       P0.
           COMPUTE R ROUNDED = FUNCTION ASIN(0.5).
           IF R = 0.523599
               DISPLAY "OK   ASIN value 1"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL ASIN value 1"
           END-IF.
           COMPUTE R ROUNDED = FUNCTION ASIN(1).
           IF R = 1.570796
               DISPLAY "OK   ASIN value 2"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL ASIN value 2"
           END-IF.
           COMPUTE R ROUNDED = FUNCTION ASIN(0.5) * 2 - FUNCTION
               ASIN(0.5).
           IF R = 0.523599
               DISPLAY "OK   ASIN in arithmetic expression"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL ASIN in arithmetic expression"
           END-IF.
           COMPUTE I = FUNCTION MOD(FUNCTION INTEGER(FUNCTION ASIN(1))
               7).
           IF OK = 1 DISPLAY "PASS" ELSE DISPLAY "FAIL".
           EXIT PROGRAM.
       END PROGRAM PASIN.
