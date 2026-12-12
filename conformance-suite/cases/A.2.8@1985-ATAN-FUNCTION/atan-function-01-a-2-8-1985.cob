      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_f32_05
      *> rules: [1989-AR-A.2.8.3-1]
      *> accept: [85]
      *>---
      *> §1989:A.2.8.3 AR1 - argument-1 of ATAN is class numeric: a
      *> numeric data item, a numeric literal and an arithmetic
      *> expression are each accepted, and the value is the arctangent
      *> (§1989:A.2.8.4 RV1, in (-pi/2, +pi/2)). ROUNDED to four.
      *> Line 1: ATAN (W-ONE), W-ONE = 1: pi/4 = 0.785398 -> 0.7854.
      *> Line 2: ATAN (-1): -pi/4 -> -0.7854.
      *> Line 3: ATAN (W-ONE - 2) = ATAN (-1) -> -0.7854.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3205.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-ONE  PIC 9      VALUE 1.
       01 W-R    PIC -9.9999.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE W-R ROUNDED = FUNCTION ATAN (W-ONE).
           DISPLAY "ATAN(1)=" W-R.
           COMPUTE W-R ROUNDED = FUNCTION ATAN (-1).
           DISPLAY "ATAN(-1)=" W-R.
           COMPUTE W-R ROUNDED = FUNCTION ATAN (W-ONE - 2).
           DISPLAY "ATAN(1-2)=" W-R.
           EXIT PROGRAM.
       END PROGRAM G85F3205.
      *>--- test
      *> id: g85_bf38_02
      *> rules: [1989-FMT-A.2.8.2, 1989-RV-A.2.8.4-1]
      *> accept: [85]
      *>---
      *> §1989:A.2.8.2 - FUNCTION ATAN ( argument-1 ) is accepted with an
      *> identifier, a literal and an arithmetic expression as argument-1;
      *> a compiler refusing the form fails.
      *> §1989:A.2.8.4 RV1 - the value approximates the arctangent and
      *> lies strictly between -pi/2 and +pi/2: ATAN(+/-1) = +/-pi/4,
      *> ATAN(0) = 0, and for +/-99999999 (arctangent pi/2 - 1E-8) the value
      *> compares below 1.570796326794896 (a value under pi/2) and above
      *> its negative. A wrong value or a value at pi/2 fails a line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3802.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A-ONE       PIC S9      VALUE +1.
       01  BIG         PIC S9(8)   VALUE +99999999.
       01  R           PIC S9V9(6).
       01  E           PIC -9.9(6).
       PROCEDURE DIVISION.
       P-MAIN.
           COMPUTE R ROUNDED = FUNCTION ATAN (A-ONE).
           MOVE R TO E.
           DISPLAY "ATAN(+1)   " E.
           COMPUTE R ROUNDED = FUNCTION ATAN (0 - A-ONE).
           MOVE R TO E.
           DISPLAY "ATAN(-1)   " E.
           COMPUTE R ROUNDED = FUNCTION ATAN (0).
           MOVE R TO E.
           DISPLAY "ATAN(0)    " E.
           COMPUTE R ROUNDED = FUNCTION ATAN (BIG).
           MOVE R TO E.
           DISPLAY "ATAN(BIG)  " E.
           IF FUNCTION ATAN (BIG) < 1.570796326794896
               DISPLAY "ATAN(BIG) BELOW +PI/2"
           ELSE
               DISPLAY "ATAN(BIG) NOT BELOW +PI/2".
           IF FUNCTION ATAN (0 - BIG) > -1.570796326794896
               DISPLAY "ATAN(-BIG) ABOVE -PI/2"
           ELSE
               DISPLAY "ATAN(-BIG) NOT ABOVE -PI/2".
           EXIT PROGRAM.
       END PROGRAM G85BF3802.
      *>--- test
      *> id: 1989-GR-A_2_8_1-p1
      *> rules: [1989-GR-A.2.8.1-p1]
      *> accept: [85]
      *>---
      *> §1989:A.2.8.1 p1 (CODASYL COBOL JOURNAL OF DEVELOPMENT 1973).
      *> An output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-20.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> s-20 probe atan-85: ATAN value; type numeric (arithmetic use; INTEGER(...) as integer argument is the control)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PATAN.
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
           COMPUTE R ROUNDED = FUNCTION ATAN(1).
           IF R = 0.785398
               DISPLAY "OK   ATAN value 1"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL ATAN value 1"
           END-IF.
           COMPUTE R ROUNDED = FUNCTION ATAN(0).
           IF R = 0
               DISPLAY "OK   ATAN value 2"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL ATAN value 2"
           END-IF.
           COMPUTE R ROUNDED = FUNCTION ATAN(1) * 2 - FUNCTION ATAN(1).
           IF R = 0.785398
               DISPLAY "OK   ATAN in arithmetic expression"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL ATAN in arithmetic expression"
           END-IF.
           COMPUTE I = FUNCTION MOD(FUNCTION INTEGER(FUNCTION ATAN(0))
               7).
           IF OK = 1 DISPLAY "PASS" ELSE DISPLAY "FAIL".
           EXIT PROGRAM.
       END PROGRAM PATAN.
