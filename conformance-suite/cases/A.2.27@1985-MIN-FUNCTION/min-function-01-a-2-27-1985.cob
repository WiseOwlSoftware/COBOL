      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1989-AR-A_2_27_3-1
      *> rules: [1989-AR-A.2.27.3-1]
      *> portable: unverified
      *>---
      *> §1989:A.2.27.3 AR1 (THE MIN FUNCTION). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL1627 there; a compiler that accepts it fails.
      *> Placed from written and run by the triage of the drafts that
      *> did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. MINTEST.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  A-ALP PIC X VALUE "A".
000600 PROCEDURE DIVISION.
000700 MAIN-PARA.
000800     DISPLAY FUNCTION MIN (A-ALP 3).
000900     STOP RUN.
      *>--- test
      *> id: g85_f33_03
      *> rules: [1989-AR-A.2.27.3-1]
      *> accept: [85]
      *>---
      *> §1989:A.2.27.3 AR1 - more than one argument-1 of one class, with
      *> alphabetic and alphanumeric arguments mixed (lines 1, 2: PIC A
      *> beside PIC X) and all-numeric arguments (lines 3, 4), each
      *> accepted and giving the least value (RV1). A refusal of the mix,
      *> or a wrong selection, fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3303.
      * The alphanumeric comparisons MAX and MIN choose by follow the
      * program collating sequence (§1989:A.2.27.4 RV1), the
      * implementor's unless an ALPHABET clause names it: STANDARD-1
      * fixes the order the expected output holds.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A3 PIC A(3) VALUE "CAT".
       01 W-X5 PIC X(5) VALUE "DOG".
       01 W-X4 PIC X(4) VALUE "ABC".
       01 W-A2 PIC A(2) VALUE "ZZ".
       01 W-I1 PIC 9(2) VALUE 17.
       01 W-I2 PIC 9(2) VALUE 42.
       01 W-N1 PIC 9V9 VALUE 4.5.
       01 W-R PIC 9(2)V9.
       01 W-E PIC Z9.9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "[" FUNCTION MIN (W-A3 W-X5) "]".
           DISPLAY "[" FUNCTION MIN (W-X5 W-A2) "]".
           COMPUTE W-R = FUNCTION MIN (W-I1 W-I2 W-N1).
           MOVE W-R TO W-E.
           DISPLAY W-E.
           COMPUTE W-R = FUNCTION MIN (W-I2 W-I1).
           MOVE W-R TO W-E.
           DISPLAY W-E.
           EXIT PROGRAM.
       END PROGRAM G85F3303.
      *>--- test
      *> id: g85_bf39_04
      *> rules: [1989-FMT-A.2.27.2]
      *> accept: [85]
      *>---
      *> §1989:A.2.27.2 - FUNCTION MIN ( { argument-1 } ... ): one
      *> argument (N1), three integer arguments (N2), three numeric
      *> arguments (N3), and four and three alphanumeric arguments
      *> (N4, N5) are all legal forms of the repetition; a compiler
      *> that refuses one rejects legal source, and one that reads
      *> only some arguments returns a wrong least value
      *> (§1989:A.2.27.4 RV1): N2 03, N3 -1.5, N4 [W], N5 [CA].
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3904.
      * The alphanumeric comparisons MAX and MIN choose by follow the
      * program collating sequence (§1989:A.2.27.4 RV1), the
      * implementor's unless an ALPHABET clause names it: STANDARD-1
      * fixes the order the expected output holds.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-I PIC 99.
       01 W-S PIC S9V9.
       01 W-N PIC -9.9.
       01  W-I-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "N1=[" FUNCTION MIN ("Q") "]".
           COMPUTE W-I = FUNCTION MIN (11 3 7).
           MOVE W-I TO W-I-E
           DISPLAY "N2=" W-I-E.
           COMPUTE W-S = FUNCTION MIN (2.5 3 -1.5).
           MOVE W-S TO W-N.
           DISPLAY "N3=" W-N.
           DISPLAY "N4=[" FUNCTION MIN ("Z" "Y" "X" "W") "]".
           DISPLAY "N5=[" FUNCTION MIN ("CB" "CA" "D") "]".
           EXIT PROGRAM.
       END PROGRAM G85BF3904.
      *>--- test
      *> id: 1989-GR-A_2_27_1-T1_1
      *> rules: [1989-GR-A.2.27.1-T1.1]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The program reads a place in the
      *> collating sequence (FUNCTION MIN) and fixes none: without a
      *> PROGRAM COLLATING SEQUENCE clause "the program collating
      *> sequence is the native collating sequence" (§1985:VI.4.4.4
      *> GR6), which the implementor defines, so the value read (and
      *> the order, where the function compares) is the implementor's
      *> and no portable program observes it. FUNCTION MIN compares
      *> "according to the rules for simple conditions" (§1989:A.2.27.4
      *> RV1). No portable program observes the expected lines, so the
      *> test stays out of the portable suite and WiseOwl alone runs
      *> it.
      *> §1989:A.2.27.1 Table 1 row 1 (THE MIN FUNCTION). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-21.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S21MINA.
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
           MOVE FUNCTION MIN(A1 A2) TO X.
           IF NOT (X = "CAT")
               DISPLAY "BAD MINA1" MOVE 1 TO E.
           MOVE FUNCTION MIN(A1 A2)(2:1) TO X.
           IF NOT (X = "A")
               DISPLAY "BAD MINA2" MOVE 1 TO E.
           MOVE FUNCTION MIN(A2 A1) TO X.
           IF E = 0 DISPLAY "S21MINA OK" ELSE DISPLAY "S21MINA FAIL".
           EXIT PROGRAM.
       END PROGRAM S21MINA.
      *>--- test
      *> id: 1989-GR-A_2_27_1-T1_2
      *> rules: [1989-GR-A.2.27.1-T1.2, 1989-GR-A.2.27.1-p1]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The program reads a place in the
      *> collating sequence (FUNCTION MIN) and fixes none: without a
      *> PROGRAM COLLATING SEQUENCE clause "the program collating
      *> sequence is the native collating sequence" (§1985:VI.4.4.4
      *> GR6), which the implementor defines, so the value read (and
      *> the order, where the function compares) is the implementor's
      *> and no portable program observes it. FUNCTION MIN compares
      *> "according to the rules for simple conditions" (§1989:A.2.27.4
      *> RV1). No portable program observes the expected lines, so the
      *> test stays out of the portable suite and WiseOwl alone runs
      *> it.
      *> §1989:A.2.27.1 Table 1 row 2; §1989:A.2.27.1 p1 (THE MIN
      *> FUNCTION). An output test: the program must translate and run
      *> at 85 and DISPLAY exactly the lines its .out holds, the outcome
      *> the rule requires. Placed from written and run by the PB5453
      *> reader of lineage-reads-1985/s-21.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S21MINX.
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
           MOVE FUNCTION MIN("ZEBRA" "APE" "MANGO") TO X.
           IF NOT (X = "APE")
               DISPLAY "BAD MINX1" MOVE 1 TO E.
           MOVE FUNCTION MIN("PEAR" "APEX")(2:3) TO X.
           IF NOT (X = "PEX")
               DISPLAY "BAD MINX2" MOVE 1 TO E.
           MOVE FUNCTION MIN("B" "A") TO X.
           IF E = 0 DISPLAY "S21MINX OK" ELSE DISPLAY "S21MINX FAIL".
           EXIT PROGRAM.
       END PROGRAM S21MINX.
      *>--- test
      *> id: 1989-GR-A_2_27_1-T1_3
      *> rules: [1989-GR-A.2.27.1-T1.3]
      *> accept: [85]
      *>---
      *> §1989:A.2.27.1 Table 1 row 3 (THE MIN FUNCTION). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-21.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S21MINI.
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
           COMPUTE R = FUNCTION MIN(7 3 5).
           IF NOT (R = 3)
               DISPLAY "BAD MINI1" MOVE 1 TO E.
           COMPUTE W = FUNCTION MOD(FUNCTION MIN(7 3 5) 2).
           IF NOT (W = 1)
               DISPLAY "BAD MINI2" MOVE 1 TO E.
           IF E = 0 DISPLAY "S21MINI OK" ELSE DISPLAY "S21MINI FAIL".
           EXIT PROGRAM.
       END PROGRAM S21MINI.
      *>--- test
      *> id: 1989-GR-A_2_27_1-T1_4
      *> rules: [1989-GR-A.2.27.1-T1.4]
      *> accept: [85]
      *>---
      *> §1989:A.2.27.1 Table 1 row 4 (THE MIN FUNCTION). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-21.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S21MINN.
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
           COMPUTE R = FUNCTION MIN(7 3.5 5).
           IF NOT (R = 3.5)
               DISPLAY "BAD MINN1" MOVE 1 TO E.
           COMPUTE W = FUNCTION MIN(7 3.5 5) + 0.
           IF E = 0 DISPLAY "S21MINN OK" ELSE DISPLAY "S21MINN FAIL".
           EXIT PROGRAM.
       END PROGRAM S21MINN.
      *>--- test
      *> id: g85_bf40_04
      *> rules: [1989-RV-A.2.27.4-1, 1989-RV-A.2.27.4-2]
      *> accept: [85]
      *>---
      *> §1989:A.2.27.4 RV1 - the content of the least argument-1,
      *> compared by the rules for simple conditions; §1989:A.2.27.4 RV2
      *> - of equal least values the leftmost argument-1 is returned.
      *> §1985:VI.6.3.1.1.1 - numeric operands compare by algebraic
      *> value; the length of a literal is not significant.
      *> §1985:VI.6.3.1.1.2 - a shorter nonnumeric operand is extended
      *> on the right by spaces. MIN1/MIN2 fail on a digit-count, text
      *> or unsigned compare; MIN3 if length or a numeric compare
      *> decides; "AB " and "AB" are equal once space-extended, so MIN4
      *> and MIN5 return the leftmost content (three characters, then
      *> two) and fail if the other is returned.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF4004.
      * The alphanumeric comparisons MAX and MIN choose by follow the
      * program collating sequence (§1989:A.2.27.4 RV1), the
      * implementor's unless an ALPHABET clause names it: STANDARD-1
      * fixes the order the expected output holds.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NEG20 PIC S9(2) VALUE -20.
       01 N1 PIC S9(3) VALUE -5.
       01 N2 PIC S9(3)V9 VALUE +3.5.
       01 N3 PIC 9(1) VALUE 2.
       01 R PIC -9(3).9(3).
       01 I PIC 9.
       01 A1 PIC X(4) VALUE "AZZZ".
       01 A2 PIC X(1) VALUE "B".
       PROCEDURE DIVISION.
       P1.
           COMPUTE R = FUNCTION MIN (9 10.5 2.25).
           DISPLAY "MIN1 " R.
           COMPUTE R = FUNCTION MIN (N3 N2 N1).
           DISPLAY "MIN2 " R.
           DISPLAY "MIN3 " FUNCTION MIN (A2 A1).
           DISPLAY "MIN4 [" FUNCTION MIN ("AB " "AB") "]".
           DISPLAY "MIN5 [" FUNCTION MIN ("AB" "AB ") "]".
           EXIT PROGRAM.
       END PROGRAM G85BF4004.
      *>--- test
      *> id: g85_f38_01
      *> rules: [1989-RV-A.2.27.4-3]
      *> accept: [85]
      *>---
      *> §1989:A.2.27.4 RV3 - an alphanumeric MIN returns a value
      *> the size of the SELECTED argument-1, not of the longest or
      *> shortest argument. Each leg DISPLAYs the result between
      *> brackets and its FUNCTION LENGTH. Leg 1 selects the 2-char
      *> argument from sizes 6/2/4 (a result padded to the longest
      *> prints [AB    ] 06); leg 2 selects the 7-char argument over
      *> a 4-char one (a result cut to the shortest prints [ABAC]);
      *> leg 3 mixes an alphabetic and an alphanumeric argument
      *> (§1989:A.2.27.3 AR1; the function type is alphanumeric per
      *> §1989:A.2.27.1) and selects the 3-char alphabetic one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3801.
      * The alphanumeric comparisons MAX and MIN choose by follow the
      * program collating sequence (§1989:A.2.27.4 RV1), the
      * implementor's unless an ALPHABET clause names it: STANDARD-1
      * fixes the order the expected output holds.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-LONG      PIC X(6) VALUE "ZEBRAS".
       01  W-SHORT     PIC X(2) VALUE "AB".
       01  W-MID       PIC X(4) VALUE "MANY".
       01  W-SEVEN     PIC X(7) VALUE "ABACUSX".
       01  W-ALPHA     PIC A(3) VALUE "CAT".
       01  W-LEN       PIC 99.
       01  W-LEN-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE W-LEN = FUNCTION LENGTH
               (FUNCTION MIN (W-LONG W-SHORT W-MID)).
           MOVE W-LEN TO W-LEN-E
           DISPLAY "LEG1 [" FUNCTION MIN (W-LONG W-SHORT W-MID)
               "] " W-LEN-E.
           COMPUTE W-LEN = FUNCTION LENGTH
               (FUNCTION MIN (W-MID W-SEVEN)).
           MOVE W-LEN TO W-LEN-E
           DISPLAY "LEG2 [" FUNCTION MIN (W-MID W-SEVEN)
               "] " W-LEN-E.
           COMPUTE W-LEN = FUNCTION LENGTH
               (FUNCTION MIN (W-ALPHA W-MID)).
           MOVE W-LEN TO W-LEN-E
           DISPLAY "LEG3 [" FUNCTION MIN (W-ALPHA W-MID)
               "] " W-LEN-E.
           EXIT PROGRAM.
       END PROGRAM G85F3801.
