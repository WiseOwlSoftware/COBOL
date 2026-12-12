      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1989-AR-A_2_29_3-1
      *> rules: [1989-AR-A.2.29.3-1]
      *> accept: [85]
      *>---
      *> §1989:A.2.29.3 AR1 (THE NUMVAL FUNCTION). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-N PIC S999V99.
       01  WS-E PIC -999.99.
       PROCEDURE DIVISION.
       P1.
           COMPUTE WS-N = FUNCTION NUMVAL (" 12.50 CR ").
           MOVE WS-N TO WS-E.
           DISPLAY WS-E.
           COMPUTE WS-N = FUNCTION NUMVAL (" + 3.5 ").
           MOVE WS-N TO WS-E.
           DISPLAY WS-E.
           EXIT PROGRAM.
       END PROGRAM NUMV.
      *>--- test
      *> id: 1989-AR-A_2_29_3-2
      *> rules: [1989-AR-A.2.29.3-2]
      *> accept: [85]
      *>---
      *> §1989:A.2.29.3 AR2 (THE NUMVAL FUNCTION). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMV18.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-NUM  PIC 9(18).
       01  W-ARG  PIC X(20) VALUE "  123456789012345678".
       01  W-NUM-E PIC ZZZZZZZZZZZZZZZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE W-NUM = FUNCTION NUMVAL (W-ARG).
           MOVE W-NUM TO W-NUM-E
           DISPLAY W-NUM-E.
           EXIT PROGRAM.
       END PROGRAM NUMV18.
      *>--- test
      *> id: g85_bf41_03
      *> rules: [1989-FMT-A.2.29.2]
      *> accept: [85]
      *>---
      *> §1989:A.2.29.2 - the general format FUNCTION NUMVAL
      *> ( argument-1 ): one argument, a nonnumeric literal (N1, N3,
      *> N4, N5) or an alphanumeric data item (N2). Each value is
      *> "the numeric value represented by argument-1" (§1989:A.2.29.4
      *> RV1):
      *>   N1 "  -12.5 "   leading sign, spaces ignored  = -12.5
      *>   N2 ARG " 123 "  data item                     =  123
      *>   N3 ".75"        the ". digit" form            =   0.75
      *>   N4 "8.5-"       trailing sign (format 2)      =  -8.5
      *>   N5 "+ 4"        sign, space, digits           =   4
      *> V is PIC -9(3).99, so each line shows a sign position (space
      *> or minus), three digits, a point and two digits. A leg fails
      *> on a refused format or argument, or a wrong value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF4103.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ARG             PIC X(8) VALUE " 123 ".
       01  V               PIC -9(3).99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE V = FUNCTION NUMVAL ("  -12.5 ").
           DISPLAY "N1=" V.
           COMPUTE V = FUNCTION NUMVAL (ARG).
           DISPLAY "N2=" V.
           COMPUTE V = FUNCTION NUMVAL (".75").
           DISPLAY "N3=" V.
           COMPUTE V = FUNCTION NUMVAL ("8.5-").
           DISPLAY "N4=" V.
           COMPUTE V = FUNCTION NUMVAL ("+ 4").
           DISPLAY "N5=" V.
           EXIT PROGRAM.
       END PROGRAM G85BF4103.
      *>--- test
      *> id: 1989-GR-A_2_29_1-p1
      *> rules: [1989-GR-A.2.29.1-p1]
      *> accept: [85]
      *>---
      *> §1989:A.2.29.1 p1 (THE NUMVAL FUNCTION). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-21.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S21NUMV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(6)V9(6) VALUE 0.
       01 W PIC S9(6)V9(6) VALUE 0.
       01 X PIC X(30) VALUE SPACES.
       01 A1 PIC A(3) VALUE "DOG".
       01 A2 PIC A(3) VALUE "CAT".
       01 C1 PIC X VALUE LOW-VALUE.
       01 E PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       P-1.
           COMPUTE R = FUNCTION NUMVAL("  -12.5  ").
           IF NOT (R = -12.5)
               DISPLAY "BAD NV1" MOVE 1 TO E.
           COMPUTE R = FUNCTION NUMVAL(" 42").
           IF NOT (R = 42)
               DISPLAY "BAD NV2" MOVE 1 TO E.
           COMPUTE W = FUNCTION NUMVAL("4") + 0.
           IF E = 0 DISPLAY "S21NUMV OK" ELSE DISPLAY "S21NUMV FAIL".
           EXIT PROGRAM.
       END PROGRAM S21NUMV.
      *>--- test
      *> id: g85_f38_04
      *> rules: [1989-RV-A.2.29.4-1]
      *> accept: [85]
      *>---
      *> §1989:A.2.29.4 RV1 - NUMVAL returns the numeric value its
      *> argument represents, over each branch of §1989:A.2.29.3 AR1's
      *> two formats: digits alone, a leading sign with spaces around
      *> it, a fraction with no integer digits, a decimal point with
      *> no fraction digits, and the trailing +, -, CR and DB forms
      *> (CR, DB and - negative). Each value is shown through the
      *> edited picture -9(5).9(4): a lost sign, a misplaced decimal
      *> point or a dropped fraction changes a line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3804.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-E         PIC -9(5).9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE W-E = FUNCTION NUMVAL ("123").
           DISPLAY "N1 " W-E.
           COMPUTE W-E = FUNCTION NUMVAL ("  - 12.5  ").
           DISPLAY "N2 " W-E.
           COMPUTE W-E = FUNCTION NUMVAL ("+3").
           DISPLAY "N3 " W-E.
           COMPUTE W-E = FUNCTION NUMVAL (".25").
           DISPLAY "N4 " W-E.
           COMPUTE W-E = FUNCTION NUMVAL ("7.").
           DISPLAY "N5 " W-E.
           COMPUTE W-E = FUNCTION NUMVAL ("4.75 CR").
           DISPLAY "N6 " W-E.
           COMPUTE W-E = FUNCTION NUMVAL (" 9DB ").
           DISPLAY "N7 " W-E.
           COMPUTE W-E = FUNCTION NUMVAL ("8 -").
           DISPLAY "N8 " W-E.
           COMPUTE W-E = FUNCTION NUMVAL ("6+").
           DISPLAY "N9 " W-E.
           EXIT PROGRAM.
       END PROGRAM G85F3804.
