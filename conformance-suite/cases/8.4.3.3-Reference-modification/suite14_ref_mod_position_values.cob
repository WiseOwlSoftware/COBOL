      *>--- conformance-case
      *> id: suite14_ref_mod_position_values
      *> rules: [2002-GR-8.4.2.3.3-5, 2014-GR-8.4.2.3.3-5,
      *>    GR-8.4.3.3.4-5]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:8.4.2.3.3 GR5 b and c (§2002:8.4.2.3.3 GR5,
      *> §2023:8.4.3.3.4 GR5): the leftmost position and the length
      *> shall each be a positive nonzero integer; for a noninteger
      *> value or one outside the item, "the EC-BOUND-REF-MOD exception
      *> condition is set to exist".
      *> Six MOVE statements in turn have a leftmost position of zero,
      *> one of 1.5, a length of 1.5, a leftmost position past the
      *> item, one of -1 and a length of -1. The declarative takes the
      *> condition each time and resumes at the next statement. With
      *> position 2 and length 3 the next MOVE is successful, and so is
      *> the last, whose leftmost position is equal to the number of
      *> positions. A compiler that tests for zero alone, or reads the
      *> value without its sign, passes a -1.
       >>TURN EC-BOUND-REF-MOD CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WC5DDE9F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(6) VALUE "ABCDEF".
       01  R PIC X(3).
       01  Z PIC 9 VALUE 0.
       01  H PIC 9V9 VALUE 1.5.
       01  S PIC 9 VALUE 7.
       01  T PIC 9 VALUE 2.
       01  M PIC S9 VALUE -1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-REF-MOD.
       D-P.
           DISPLAY FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           DISPLAY "LEFTMOST 0"
           MOVE X (Z:1) TO R
           DISPLAY "LEFTMOST 1.5"
           MOVE X (H:1) TO R
           DISPLAY "LENGTH 1.5"
           MOVE X (1:H) TO R
           DISPLAY "LEFTMOST 7"
           MOVE X (S:1) TO R
           DISPLAY "LEFTMOST -1"
           MOVE X (M:1) TO R
           DISPLAY "LENGTH -1"
           MOVE X (1:M) TO R
           DISPLAY "LEFTMOST 2"
           MOVE X (T:3) TO R
           DISPLAY R
           DISPLAY "LEFTMOST 6"
           MOVE 6 TO S
           MOVE X (S:1) TO R
           DISPLAY R
           STOP RUN.
