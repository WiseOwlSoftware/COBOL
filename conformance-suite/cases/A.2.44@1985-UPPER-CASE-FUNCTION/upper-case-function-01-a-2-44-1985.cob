      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1989-AR-A_2_44_3-1
      *> rules: [1989-AR-A.2.44.3-1]
      *> portable: unverified
      *>---
      *> §1989:A.2.44.3 AR1 (THE UPPER-CASE FUNCTION). A refusal: the
      *> rule forbids line 10 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL1627 there; a compiler that accepts it
      *> fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UCTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(3) VALUE "abc".
       01  N PIC 9(3) VALUE 123.
       01  R PIC X(3).
       PROCEDURE DIVISION.
       P1.
           MOVE FUNCTION UPPER-CASE (N) TO R.
           DISPLAY R.
           STOP RUN.
      *>--- test
      *> id: 1989-FMT-A_2_44_2
      *> rules: [1989-FMT-A.2.44.2]
      *> accept: [85]
      *>---
      *> §1989:A.2.44.2 (THE UPPER-CASE FUNCTION). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UPCASE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-IN  PIC X(5) VALUE "abcDe".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY FUNCTION UPPER-CASE ( WS-IN ).
           EXIT PROGRAM.
       END PROGRAM UPCASE.
      *>--- test
      *> id: 1989-RV-A_2_44_1-p1
      *> rules: [1989-RV-A.2.44.1-p1]
      *> accept: [85]
      *>---
      *> §1989:A.2.44.1 p1 (THE UPPER-CASE FUNCTION). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-21.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S21UPC.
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
           MOVE FUNCTION UPPER-CASE("abC1z") TO X.
           IF NOT (X = "ABC1Z")
               DISPLAY "BAD UPC1" MOVE 1 TO E.
           MOVE ALL "*" TO X.
           MOVE FUNCTION UPPER-CASE("ab") TO X(1:2).
           IF NOT (X(1:3) = "AB*")
               DISPLAY "BAD UPC2" MOVE 1 TO E.
           MOVE FUNCTION UPPER-CASE("xyz")(3:1) TO X.
           IF NOT (X = "Z")
               DISPLAY "BAD UPC3" MOVE 1 TO E.
           MOVE FUNCTION UPPER-CASE("1") TO X.
           IF E = 0 DISPLAY "S21UPC OK" ELSE DISPLAY "S21UPC FAIL".
           EXIT PROGRAM.
       END PROGRAM S21UPC.
      *>--- test
      *> id: g85_f37_01
      *> rules: [1989-RV-A.2.44.4-1]
      *> accept: [85]
      *>---
      *> §1989:A.2.44.4 RV1 - UPPER-CASE returns argument-1 with each
      *> lowercase letter replaced by its uppercase letter and every
      *> other character the same. Legs: an alphanumeric item mixing
      *> lower, upper, digits, space and specials (a leg fails if a
      *> lowercase letter is left, an uppercase letter or a non-letter
      *> changes); an alphabetic item (class alphabetic is an allowed
      *> argument, A.2.44.3 AR1); a nonnumeric literal argument.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3701.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC     PIC X(12) VALUE "abc-XyZ 9z!q".
       01 ALF     PIC A(5)  VALUE "mixEd".
       01 T12     PIC X(12).
       01 T5      PIC X(5).
       01 T3      PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION UPPER-CASE (SRC) TO T12.
           DISPLAY "[" T12 "]".
           MOVE FUNCTION UPPER-CASE (ALF) TO T5.
           DISPLAY "[" T5 "]".
           MOVE FUNCTION UPPER-CASE ("x1y") TO T3.
           DISPLAY "[" T3 "]".
           DISPLAY "[" SRC "]".
           EXIT PROGRAM.
       END PROGRAM G85F3701.
      *>--- test
      *> id: 1989-RV-A_2_44_4-2
      *> rules: [1989-RV-A.2.44.4-2]
      *> accept: [85]
      *>---
      *> §1989:A.2.44.4 RV2 (THE UPPER-CASE FUNCTION). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UCLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-IN   PIC X(3) VALUE "abc".
       01  WS-LEN  PIC 9(2).
       01  WS-LEN-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE WS-LEN =
               FUNCTION LENGTH (FUNCTION UPPER-CASE (WS-IN)).
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY WS-LEN-E.
           DISPLAY "[" FUNCTION UPPER-CASE (WS-IN) "]".
           EXIT PROGRAM.
       END PROGRAM UCLEN.
