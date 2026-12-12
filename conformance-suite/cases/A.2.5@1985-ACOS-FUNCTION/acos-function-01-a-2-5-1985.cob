      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_f32_02
      *> rules: [1989-AR-A.2.5.3-1]
      *> accept: [85]
      *>---
      *> §1989:A.2.5.3 AR1 - argument-1 of ACOS is class numeric: a
      *> numeric data item, a numeric literal and an arithmetic
      *> expression are each accepted, and the value is the arccosine
      *> (§1989:A.2.5.4 RV1, radians in [0, pi]). Results are ROUNDED
      *> to four places, so an approximation within 5E-5 prints alike.
      *> Line 1: ACOS (W-NEG), W-NEG = -1: pi = 3.14159... -> 3.1416.
      *> Line 2: ACOS (0.5): pi/3 = 1.047197... -> 1.0472.
      *> Line 3: ACOS (W-NEG + 1) = ACOS (0): pi/2 = 1.570796 -> 1.5708.
      *> A refused argument, or a dropped sign (ACOS (1) = 0), fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3202.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-NEG  PIC S9     VALUE -1.
       01 W-R    PIC -9.9999.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE W-R ROUNDED = FUNCTION ACOS (W-NEG).
           DISPLAY "ACOS(-1)=" W-R.
           COMPUTE W-R ROUNDED = FUNCTION ACOS (0.5).
           DISPLAY "ACOS(0.5)=" W-R.
           COMPUTE W-R ROUNDED = FUNCTION ACOS (W-NEG + 1).
           DISPLAY "ACOS(-1+1)=" W-R.
           EXIT PROGRAM.
       END PROGRAM G85F3202.
      *>--- test
      *> id: g85_f34_01
      *> rules: [1989-FMT-A.2.5.2]
      *> accept: [85]
      *>---
      *> §1989:A.2.5.2 - FUNCTION ACOS ( argument-1 ), argument-1 as a
      *> literal, an identifier and an arithmetic expression
      *> (§1989:A.2.2). §1989:A.2.5.4 RV1 bounds the arccosine to [0,
      *> pi]; the value is an approximation, so each leg is pinned by a
      *> narrow range: acos(1) = 0, acos(-1) = pi = 3.14159265..,
      *> acos(0) = 1.57079632.. (R truncates to 6 places). A leg fails
      *> if the format is refused, if the argument is not passed, or if
      *> the value leaves its range.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3401.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R  PIC S9V9(6).
       01  X  PIC S9V9 VALUE -1.0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = FUNCTION ACOS ( 1 ).
           IF R NOT < 0 AND R NOT > 0.000001
               DISPLAY "ACOS-LIT OK"
           ELSE
               DISPLAY "ACOS-LIT BAD"
           END-IF.
           COMPUTE R = FUNCTION ACOS ( X ).
           IF R NOT < 3.141592 AND R NOT > 3.141593
               DISPLAY "ACOS-ID OK"
           ELSE
               DISPLAY "ACOS-ID BAD"
           END-IF.
           COMPUTE R = FUNCTION ACOS ( X + 1 ).
           IF R NOT < 1.570796 AND R NOT > 1.570797
               DISPLAY "ACOS-EXPR OK"
           ELSE
               DISPLAY "ACOS-EXPR BAD"
           END-IF.
           EXIT PROGRAM.
       END PROGRAM G85F3401.
      *>--- test
      *> id: 1989-GR-A_2_5_1-p1
      *> rules: [1989-GR-A.2.5.1-p1]
      *> accept: [85]
      *>---
      *> §1989:A.2.5.1 p1 (CODASYL COBOL JOURNAL OF DEVELOPMENT 1968).
      *> An output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-20.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> s-20 probe acos-85: ACOS value; type numeric (arithmetic use; INTEGER(...) as integer argument is the control)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PACOS.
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
           COMPUTE R ROUNDED = FUNCTION ACOS(0.5).
           IF R = 1.047198
               DISPLAY "OK   ACOS value 1"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL ACOS value 1"
           END-IF.
           COMPUTE R ROUNDED = FUNCTION ACOS(-1).
           IF R = 3.141593
               DISPLAY "OK   ACOS value 2"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL ACOS value 2"
           END-IF.
           COMPUTE R ROUNDED = FUNCTION ACOS(0.5) * 2 - FUNCTION
               ACOS(0.5).
           IF R = 1.047198
               DISPLAY "OK   ACOS in arithmetic expression"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL ACOS in arithmetic expression"
           END-IF.
           COMPUTE I = FUNCTION MOD(FUNCTION INTEGER(FUNCTION ACOS(-1))
               7).
           IF OK = 1 DISPLAY "PASS" ELSE DISPLAY "FAIL".
           EXIT PROGRAM.
       END PROGRAM PACOS.
