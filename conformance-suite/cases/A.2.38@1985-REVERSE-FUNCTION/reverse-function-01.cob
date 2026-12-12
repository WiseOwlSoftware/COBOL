      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1989-AR-A_2_38_3-1
      *> rules: [1989-AR-A.2.38.3-1]
      *> portable: unverified
      *>---
      *> §1989:A.2.38.3 AR1 (THE REVERSE FUNCTION). A refusal: the rule
      *> forbids line 10 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL1627 there; a compiler that accepts it fails.
      *> Placed from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REVTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(3) VALUE "AB1".
       01  N PIC 9(3) VALUE 123.
       01  R PIC X(3).
       PROCEDURE DIVISION.
       P1.
           MOVE FUNCTION REVERSE (N) TO R.
           DISPLAY R.
           STOP RUN.
      *>--- test
      *> id: w85_1989-AR-A_2_38_3-1
      *> rules: [1989-AR-A.2.38.3-1, 1989-AR-A.2.22.3-1, 1989-AR-A.2.44.3-1]
      *> accept: [85]
      *>---
      *> Rows 1989-AR-A.2.38.3-1 (REVERSE), 1989-AR-A.2.22.3-1
      *>   (LOWER-CASE) and 1989-AR-A.2.44.3-1 (UPPER-CASE),
      *>   each of which states "Argument-1 must be class
      *>   alphabetic or alphanumeric and must be at least one
      *>   character in length." (§1989:A.2.38.3 AR1,
      *>   §1989:A.2.22.3 AR1, §1989:A.2.44.3 AR1): the legal
      *>   forms. The arguments are an alphabetic item (AL),
      *>   an alphanumeric item (AX) and a one-character
      *>   literal, the shortest legal length.
      *> Derivation. REVERSE returns the characters of the
      *>   argument in reverse order, of the same length
      *>   (§1989:A.2.38.4 RV1: "the character in position j
      *>   of the returned value is the character from
      *>   position n-j+1 of argument-1"): AbC gives CbA, aB1d
      *>   gives d1Ba, Z gives Z. UPPER-CASE replaces each
      *>   lowercase letter by the corresponding uppercase
      *>   letter and keeps the length: AbC gives ABC, aB1d
      *>   gives AB1D, q gives Q. LOWER-CASE replaces each
      *>   uppercase letter by the corresponding lowercase
      *>   letter: AbC gives abc, aB1d gives ab1d, Q gives q.
      *>   The digit 1 is no letter and stays. The brackets
      *>   show the lengths.
      *> How it can fail: a compiler that refuses an
      *>   alphabetic or one-character argument, changes the
      *>   length or the digit, or reverses wrongly.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85CASEFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  AL     PIC A(3) VALUE "AbC".
       01  AX     PIC X(4) VALUE "aB1d".
       01  O1     PIC X.
       01  O3     PIC X(3).
       01  O4     PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION REVERSE (AL) TO O3.
           DISPLAY "R1=[" O3 "]".
           MOVE FUNCTION REVERSE (AX) TO O4.
           DISPLAY "R2=[" O4 "]".
           MOVE FUNCTION REVERSE ("Z") TO O1.
           DISPLAY "R3=[" O1 "]".
           MOVE FUNCTION UPPER-CASE (AL) TO O3.
           DISPLAY "U1=[" O3 "]".
           MOVE FUNCTION UPPER-CASE (AX) TO O4.
           DISPLAY "U2=[" O4 "]".
           MOVE FUNCTION UPPER-CASE ("q") TO O1.
           DISPLAY "U3=[" O1 "]".
           MOVE FUNCTION LOWER-CASE (AL) TO O3.
           DISPLAY "L1=[" O3 "]".
           MOVE FUNCTION LOWER-CASE (AX) TO O4.
           DISPLAY "L2=[" O4 "]".
           MOVE FUNCTION LOWER-CASE ("Q") TO O1.
           DISPLAY "L3=[" O1 "]".
           EXIT PROGRAM.
       END PROGRAM W85CASEFN.
      *>--- test
      *> id: g85_f39_03
      *> rules: [1989-FMT-A.2.38.2, 1989-RV-A.2.38.4-1]
      *> accept: [85]
      *>---
      *> §1989:A.2.38.2 - the general format FUNCTION REVERSE
      *> ( argument-1 ), with a literal (V1), an alphanumeric item (V2)
      *> and a one-character argument (V3). §1989:A.2.38.4 RV1 - "the
      *> character in position j of the returned value is the character
      *> from position n-j+1 of argument-1", of the same length n:
      *>   V1 REVERSE ("ABCDE")        = "EDCBA"
      *>   V2 REVERSE (W), W = "AB C " = " C BA" (5 characters)
      *>   V3 REVERSE ("Q")            = "Q"
      *> The brackets show V2's leading space and its kept length. A
      *> leg fails on a refused format or a wrong order or length.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3903.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W               PIC X(5) VALUE "AB C ".
       01  OUT5            PIC X(5).
       01  OUT1            PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION REVERSE ("ABCDE") TO OUT5.
           DISPLAY "V1=[" OUT5 "]".
           MOVE FUNCTION REVERSE (W) TO OUT5.
           DISPLAY "V2=[" OUT5 "]".
           MOVE FUNCTION REVERSE ("Q") TO OUT1.
           DISPLAY "V3=[" OUT1 "]".
           EXIT PROGRAM.
       END PROGRAM G85F3903.
      *>--- test
      *> id: 1989-RV-A_2_38_1-p1
      *> rules: [1989-RV-A.2.38.1-p1]
      *> accept: [85]
      *>---
      *> §1989:A.2.38.1 p1 (THE REVERSE FUNCTION). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-21.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S21REV.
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
           MOVE FUNCTION REVERSE("ABC") TO X.
           IF NOT (X = "CBA")
               DISPLAY "BAD REV1" MOVE 1 TO E.
           MOVE FUNCTION REVERSE("AB C ")(1:2) TO X.
           IF NOT (X = " C")
               DISPLAY "BAD REV2" MOVE 1 TO E.
           MOVE ALL "*" TO X.
           MOVE FUNCTION REVERSE("XY") TO X(1:2).
           IF NOT (X(1:3) = "YX*")
               DISPLAY "BAD REV3" MOVE 1 TO E.
           MOVE FUNCTION REVERSE("1") TO X.
           IF E = 0 DISPLAY "S21REV OK" ELSE DISPLAY "S21REV FAIL".
           EXIT PROGRAM.
       END PROGRAM S21REV.
