      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1989-AR-A_2_23_3-1
      *> rules: [1989-AR-A.2.23.3-1]
      *> portable: unverified
      *>---
      *> §1989:A.2.23.3 AR1 (THE MAX FUNCTION). A refusal: the rule
      *> forbids line 10 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL1627 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAXCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC 9(2) VALUE 12.
       01 A1 PIC X(2) VALUE "AB".
       01 A2 PIC X(2) VALUE "CD".
       PROCEDURE DIVISION.
       P1.
           DISPLAY FUNCTION MAX(A2 N1).
           STOP RUN.
      *>--- test
      *> id: pb5833-all-refmod-alphanumeric-max-min-85
      *> rules: [1989-AR-A.2.23.3-1, 1989-AR-A.2.27.3-1]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB5833. A reference-modified element under an ALL subscript is
      *> class and category alphanumeric: the reference-modifier "is applied to
      *> each of the implicitly specified elements of the table" (§1985:IV.4.3.8.4.4
      *> GR3a) and a reference-modified numeric item is "considered class and
      *> category alphanumeric" (§1985:IV.4.3.8.4.4 GR5). MAX and MIN take a list
      *> whose arguments are all alphanumeric, or a mix of alphabetic and
      *> alphanumeric ("mixing of arguments of alphabetic and alphanumeric classes
      *> is allowed", §2023:15.59.3 AR2; §2023:15.63.3 AR2).
      *> N-EL holds 11 72 33, so (2:1) reads 1 2 3 and (1:1) reads 1 7 3.
      *>   MAX (N-EL (ALL) (2:1) "1")   1 2 3 1   -> "3"
      *>   MIN (N-EL (ALL) (1:1) A-ITEM) 1 7 3 Q   -> "1" (digits collate below
      *>                                letters)
      *> Each leg fails if the ALL element is read as its numeric item: the list
      *> is then numeric against an alphanumeric literal (COBOL1627).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5833MAXMIN85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TV.
           02  FILLER  PIC X(6) VALUE "117233".
       01  T REDEFINES TV.
           02  N-EL    PIC 99 OCCURS 3.
       01  A-ITEM  PIC A    VALUE "Q".
       01  X1      PIC X.
       PROCEDURE DIVISION.
       P1.
           MOVE FUNCTION MAX (N-EL (ALL) (2:1) "1") TO X1.
           DISPLAY "MAX [" X1 "]".
           MOVE FUNCTION MIN (N-EL (ALL) (1:1) A-ITEM) TO X1.
           DISPLAY "MIN [" X1 "]".
           EXIT PROGRAM.
       END PROGRAM PB5833MAXMIN85.
      *>--- test
      *> id: g85_f33_02
      *> rules: [1989-AR-A.2.23.3-1, 1989-RV-A.2.23.4-3]
      *> accept: [85]
      *>---
      *> §1989:A.2.23.3 AR1 - more than one argument-1 of one class, with
      *> alphabetic and alphanumeric arguments mixed (lines 1, 2: PIC A
      *> beside PIC X), and all-numeric arguments (line 4, integer beside
      *> non-integer), each accepted. A refusal of the mix fails the case.
      *> §1989:A.2.23.4 RV3 - an alphanumeric MAX returns the size of the
      *> SELECTED argument-1: 5 on line 1, 2 on line 2 (the shorter
      *> argument wins), 3 on line 3, 2 on line 5 (the leftmost of two
      *> equal arguments, RV2). A result sized to the longest argument fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3302.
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
           DISPLAY "[" FUNCTION MAX (W-A3 W-X5) "]".
           DISPLAY "[" FUNCTION MAX (W-X4 W-A2) "]".
           DISPLAY "[" FUNCTION MAX (W-A3) "]".
           COMPUTE W-R = FUNCTION MAX (W-I1 W-I2 W-N1).
           MOVE W-R TO W-E.
           DISPLAY W-E.
           DISPLAY "[" FUNCTION MAX ("AB" "AB ") "]".
           EXIT PROGRAM.
       END PROGRAM G85F3302.
      *>--- test
      *> id: g85_bf39_03
      *> rules: [1989-FMT-A.2.23.2, 1989-RV-A.2.23.4-2]
      *> accept: [85]
      *>---
      *> §1989:A.2.23.2 - FUNCTION MAX ( { argument-1 } ... ): one
      *> argument (M1), three integer arguments (M2) and three numeric
      *> arguments mixing integer and noninteger (M3) are all legal
      *> forms; a compiler that refuses any of them rejects legal source.
      *> §1989:A.2.23.4 RV2 - "the content of the argument-1 returned is
      *> the leftmost argument-1 having that value" (T1-T4). The ties
      *> are alphanumeric operands of unequal size, which compare EQUAL
      *> because the shorter is extended on the right by spaces
      *> (§1989:A.2.23.4 RV1 -> §1985:VI.6.3.1.1.2 GRL2.2), and RV3 makes
      *> the returned size that of the selected argument, so the
      *> bracketed DISPLAY shows WHICH one was returned:
      *> T1 MAX("AB " "AB") -> [AB ]; T2 MAX("AB" "AB ") -> [AB];
      *> T3 MAX("A" "B " "B") -> [B ]; T4 MAX("B" "A" "B ") -> [B].
      *> A rightmost or longest choice fails T1 or T2; a choice that
      *> ignores the tie away from position 1 fails T3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3903.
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
       01 W-A PIC X(3) VALUE "AB ".
       01 W-B PIC X(2) VALUE "AB".
       01 W-I PIC 99.
       01 W-S PIC S9V9.
       01 W-N PIC -9.9.
       01  W-I-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "M1=[" FUNCTION MAX ("Q") "]".
           COMPUTE W-I = FUNCTION MAX (11 3 7).
           MOVE W-I TO W-I-E
           DISPLAY "M2=" W-I-E.
           COMPUTE W-S = FUNCTION MAX (2.5 3 -1.5).
           MOVE W-S TO W-N.
           DISPLAY "M3=" W-N.
           DISPLAY "T1=[" FUNCTION MAX (W-A W-B) "]".
           DISPLAY "T2=[" FUNCTION MAX (W-B W-A) "]".
           DISPLAY "T3=[" FUNCTION MAX ("A" "B " "B") "]".
           DISPLAY "T4=[" FUNCTION MAX ("B" "A" "B ") "]".
           EXIT PROGRAM.
       END PROGRAM G85BF3903.
      *>--- test
      *> id: 1989-GR-A_2_23_1-T1_1
      *> rules: [1989-GR-A.2.23.1-T1.1, 1989-GR-A.2.4-p6]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The program reads a place in the
      *> collating sequence (FUNCTION MAX/MIN) and fixes none: without
      *> a PROGRAM COLLATING SEQUENCE clause "the program collating
      *> sequence is the native collating sequence" (§1985:VI.4.4.4
      *> GR6), which the implementor defines, so the value read (and
      *> the order, where the function compares) is the implementor's
      *> and no portable program observes it. FUNCTION MAX compares
      *> "according to the rules for simple conditions" (§1989:A.2.23.4
      *> RV1). FUNCTION MIN compares "according to the rules for simple
      *> conditions" (§1989:A.2.27.4 RV1). No portable program observes
      *> the expected lines, so the test stays out of the portable
      *> suite and WiseOwl alone runs it.
      *> §1989:A.2.23.1 Table 1 row 1; §1989:A.2.4 p6 (THE MAX
      *> FUNCTION). An output test: the program must translate and run
      *> at 85 and DISPLAY exactly the lines its .out holds, the outcome
      *> the rule requires. Placed from written and run by the PB5453
      *> reader of lineage-reads-1985/s-20.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> s-20 probe max-alphabetic-85: MAX/MIN of alphabetic arguments: value and type (the control of max-alphabetic-type-refused-85)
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
           MOVE FUNCTION MAX(A1 A2) TO X.
           IF X = "ABD"
               DISPLAY "OK   MAX(A1 A2) content"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL MAX(A1 A2) content"
           END-IF.
           MOVE FUNCTION MIN(A1 A2) TO X.
           IF X = "ABC"
               DISPLAY "OK   MIN(A1 A2) content"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL MIN(A1 A2) content"
           END-IF.
           MOVE FUNCTION MAX(A1 A2) TO X(4:3).
           IF X(1:6) = "ABCABD"
               DISPLAY "OK   alphanumeric sending item"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL alphanumeric sending item"
           END-IF.
           COMPUTE N = FUNCTION LENGTH(FUNCTION MAX(A1 A2)).
           IF N = 3
               DISPLAY "OK   size of the selected argument"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL size of the selected argument"
           END-IF.
           IF OK = 1 DISPLAY "PASS" ELSE DISPLAY "FAIL".
           EXIT PROGRAM.
       END PROGRAM PMAXALPH.
