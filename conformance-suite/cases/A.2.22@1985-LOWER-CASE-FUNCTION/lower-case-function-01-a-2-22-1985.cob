      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1989-AR-A_2_22_3-1
      *> rules: [1989-AR-A.2.22.3-1]
      *> portable: unverified
      *>---
      *> §1989:A.2.22.3 AR1 (THE LOWER-CASE FUNCTION). A refusal: the
      *> rule forbids line 9 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL1627 there; a compiler that accepts it
      *> fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 5.
       01  A PIC X VALUE "B".
       PROCEDURE DIVISION.
       P1.
           MOVE FUNCTION LOWER-CASE (N) TO A.
           DISPLAY A.
           STOP RUN.
      *>--- test
      *> id: 1989-FMT-A_2_22_2
      *> rules: [1989-FMT-A.2.22.2]
      *> accept: [85]
      *>---
      *> §1989:A.2.22.2 (THE LOWER-CASE FUNCTION). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. LCTEST.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  WS-IN   PIC X(5) VALUE "HELLO".
000600 01  WS-OUT  PIC X(5).
000700 PROCEDURE DIVISION.
000800 P1.
000900     MOVE FUNCTION LOWER-CASE ( WS-IN ) TO WS-OUT.
001000     DISPLAY WS-OUT.
001100     EXIT PROGRAM.
       END PROGRAM LCTEST.
      *>--- test
      *> id: 1989-GR-A_2_22_1-p1
      *> rules: [1989-GR-A.2.22.1-p1]
      *> accept: [85]
      *>---
      *> §1989:A.2.22.1 p1 (THE LOWER-CASE FUNCTION). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-20.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> s-20 probe lower-case-85: LOWER-CASE: value and type (the control of lower-case-type-refused-85)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PLOWERCA.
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
           MOVE FUNCTION LOWER-CASE("AbC1-Z") TO X.
           IF X = "abc1-z"
               DISPLAY "OK   uppercase letters lowered, others kept"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL uppercase letters lowered, others kept"
           END-IF.
           COMPUTE N = FUNCTION LENGTH(FUNCTION LOWER-CASE("AbC1-Z")).
           IF N = 6
               DISPLAY "OK   same length as argument-1"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL same length as argument-1"
           END-IF.
           IF OK = 1 DISPLAY "PASS" ELSE DISPLAY "FAIL".
           EXIT PROGRAM.
       END PROGRAM PLOWERCA.
      *>--- test
      *> id: g85_bf38_06
      *> rules: [1989-RV-A.2.22.4-1]
      *> accept: [85]
      *>---
      *> §1989:A.2.22.4 RV1 - the same character string is returned with
      *> each uppercase letter replaced by its lowercase letter: lowercase
      *> letters, digits, spaces and punctuation are unchanged, for an
      *> alphanumeric item, an alphabetic item and a nonnumeric literal.
      *> A letter left uppercase, or any other character changed, fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3806.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SRC         PIC X(16)   VALUE "HELLO World 12!z".
       01  ALF         PIC A(7)    VALUE "ABC DEF".
       01  T16         PIC X(16).
       01  T7          PIC X(7).
       01  T5          PIC X(5).
       PROCEDURE DIVISION.
       P-MAIN.
           MOVE FUNCTION LOWER-CASE (SRC) TO T16.
           DISPLAY "[" T16 "]".
           MOVE FUNCTION LOWER-CASE (ALF) TO T7.
           DISPLAY "[" T7 "]".
           MOVE FUNCTION LOWER-CASE ("MiXeD") TO T5.
           DISPLAY "[" T5 "]".
           IF FUNCTION LOWER-CASE (SRC) = "hello world 12!z"
               DISPLAY "COMPARE EQUAL"
           ELSE
               DISPLAY "COMPARE UNEQUAL".
           EXIT PROGRAM.
       END PROGRAM G85BF3806.
