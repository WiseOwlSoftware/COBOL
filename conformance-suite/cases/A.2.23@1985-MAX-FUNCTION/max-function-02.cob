      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1989-GR-A_2_23_1-T1_2
      *> rules: [1989-GR-A.2.23.1-T1.2]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The program reads a place in the
      *> collating sequence (FUNCTION MAX) and fixes none: without a
      *> PROGRAM COLLATING SEQUENCE clause "the program collating
      *> sequence is the native collating sequence" (§1985:VI.4.4.4
      *> GR6), which the implementor defines, so the value read (and
      *> the order, where the function compares) is the implementor's
      *> and no portable program observes it. FUNCTION MAX compares
      *> "according to the rules for simple conditions" (§1989:A.2.23.4
      *> RV1). No portable program observes the expected lines, so the
      *> test stays out of the portable suite and WiseOwl alone runs
      *> it.
      *> §1989:A.2.23.1 Table 1 row 2 (THE MAX FUNCTION). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-20.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> s-20 probe max-alphanumeric-85: MAX of alphanumeric arguments: value and type (the control of max-alphanumeric-type-refused-85)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PMAXALPH.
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
           MOVE FUNCTION MAX("ABC" "ABD" "AB") TO X.
           IF X = "ABD"
               DISPLAY "OK   MAX content"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL MAX content"
           END-IF.
           MOVE FUNCTION MAX("Z" "ABC") TO X.
           IF X = "Z"
               DISPLAY "OK   MAX selects Z"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL MAX selects Z"
           END-IF.
           MOVE FUNCTION MAX(A1 "ABE") TO X.
           IF X = "ABE"
               DISPLAY "OK   alphabetic mixed with alphanumeric"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL alphabetic mixed with alphanumeric"
           END-IF.
           COMPUTE N = FUNCTION LENGTH(FUNCTION MAX("Z" "ABC")).
           IF N = 1
               DISPLAY "OK   size of the selected argument"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL size of the selected argument"
           END-IF.
           IF OK = 1 DISPLAY "PASS" ELSE DISPLAY "FAIL".
           EXIT PROGRAM.
       END PROGRAM PMAXALPH.
      *>--- test
      *> id: 1989-GR-A_2_23_1-T1_3
      *> rules: [1989-GR-A.2.23.1-T1.3]
      *> accept: [85]
      *>---
      *> §1989:A.2.23.1 Table 1 row 3 (THE MAX FUNCTION). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-20.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> s-20 probe max-integer-85: MAX of all-integer arguments is type integer (accepted as an integer argument); MAX returns the greatest
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PMAXINT.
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
           COMPUTE I = FUNCTION MAX(3 9 5).
           IF I = 9
               DISPLAY "OK   MAX(3 9 5) value"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL MAX(3 9 5) value"
           END-IF.
           COMPUTE I = FUNCTION MOD(FUNCTION MAX(3 9 5) 4).
           IF I = 1
               DISPLAY "OK   MAX of integers is an integer operand"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL MAX of integers is an integer operand"
           END-IF.
           MOVE 7 TO N.
           COMPUTE I = FUNCTION MOD(FUNCTION MAX(N -1) 4).
           IF I = 3
               DISPLAY "OK   integer data item argument"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL integer data item argument"
           END-IF.
           IF OK = 1 DISPLAY "PASS" ELSE DISPLAY "FAIL".
           EXIT PROGRAM.
       END PROGRAM PMAXINT.
      *>--- test
      *> id: 1989-GR-A_2_23_1-T1_4
      *> rules: [1989-GR-A.2.23.1-T1.4, 1989-GR-A.2.23.1-p1]
      *> accept: [85]
      *>---
      *> §1989:A.2.23.1 Table 1 row 4; §1989:A.2.23.1 p1 (THE MAX
      *> FUNCTION). An output test: the program must translate and run
      *> at 85 and DISPLAY exactly the lines its .out holds, the outcome
      *> the rule requires. Placed from written and run by the PB5453
      *> reader of lineage-reads-1985/s-20.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> s-20 probe max-numeric-85: MAX with some integer and some numeric arguments: value and type (the control of max-numeric-type-refused-85)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PMAXNUME.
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
           COMPUTE R = FUNCTION MAX(3 9.5 -2).
           IF R = 9.5
               DISPLAY "OK   MAX value 9.5"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL MAX value 9.5"
           END-IF.
           COMPUTE R = FUNCTION MAX(3 9.5) * 2.
           IF R = 19
               DISPLAY "OK   MAX in arithmetic expression"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL MAX in arithmetic expression"
           END-IF.
           COMPUTE R = FUNCTION MAX(4 4.0 1).
           IF R = 4
               DISPLAY "OK   equal greatest values"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL equal greatest values"
           END-IF.
           COMPUTE I = FUNCTION MOD(FUNCTION INTEGER(FUNCTION MAX(3
               9.5)) 4).
           IF I = 1
               DISPLAY "OK   INTEGER(MAX(...)) is an integer operand"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL INTEGER(MAX(...)) is an integer operand"
           END-IF.
           IF OK = 1 DISPLAY "PASS" ELSE DISPLAY "FAIL".
           EXIT PROGRAM.
       END PROGRAM PMAXNUME.
      *>--- test
      *> id: g85_bf40_01
      *> rules: [1989-RV-A.2.23.4-1]
      *> accept: [85]
      *>---
      *> §1989:A.2.23.4 RV1 - MAX returns the content of the greatest
      *> argument-1, compared by the rules for simple conditions.
      *> §1985:VI.6.3.1.1.1 - numeric operands compare by algebraic
      *> value; the length of a literal is not significant.
      *> §1985:VI.6.3.1.1.2 - a shorter nonnumeric operand is extended
      *> on the right by spaces. MAX1 fails if 9 outranks 10.5
      *> (digit-count or text order); MAX2 if the sign is ignored; MAX3
      *> if a numeric compare is used on text or length decides; MAX4 if
      *> "AB" is not space-extended.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF4001.
      * The alphanumeric comparisons MAX and MIN choose by follow the
      * program collating sequence (§1989:A.2.23.4 RV1), the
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
           COMPUTE R = FUNCTION MAX (9 10.5 NEG20).
           DISPLAY "MAX1 " R.
           COMPUTE R = FUNCTION MAX (N1 N3 N2).
           DISPLAY "MAX2 " R.
           DISPLAY "MAX3 " FUNCTION MAX (A1 A2).
           DISPLAY "MAX4 [" FUNCTION MAX ("AB" "ABC") "]".
           EXIT PROGRAM.
       END PROGRAM G85BF4001.
