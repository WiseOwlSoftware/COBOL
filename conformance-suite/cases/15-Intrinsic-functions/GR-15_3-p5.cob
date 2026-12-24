      *>--- conformance-case
      *> id: GR-15_3-p5
      *> rules: [GR-15.3-p5]
      *> accept: {from: 2023}
      *> requires: [A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.3 (Intrinsic functions). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2023 new-10 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-ALL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ARGPREC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB.
          05 T PIC S9(3) OCCURS 3.
       01 I PIC 9 VALUE 9.
       01 Z PIC 9 VALUE 0.
       01 G PIC X(5) VALUE "ABCDE".
       01 H PIC 9 VALUE 7.
       01 R PIC S9(5)V99.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D SECTION.
           USE AFTER EXCEPTION CONDITION EC-ALL.
       D-P.
           DISPLAY FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-P.
           COMPUTE R = FUNCTION SQRT(T(I))
           COMPUTE R = FUNCTION SQRT(1 / Z - 5)
           COMPUTE R = FUNCTION NUMVAL(G(H:1))
           COMPUTE R = FUNCTION SQRT(0 - 1)
           DISPLAY "END"
           STOP RUN.
