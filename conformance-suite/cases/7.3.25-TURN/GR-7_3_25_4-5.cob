      *>--- conformance-case
      *> id: GR-7_3_25_4-5
      *> rules: [GR-7.3.25.4-5]
      *> accept: {from: 2023}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:7.3.25.4 GR5 (TURN directive). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TURNSCOPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  T-ELT PIC X OCCURS 3 TIMES VALUE "A".
       01  IDX   PIC 9 VALUE 5.
       01  W     PIC X VALUE SPACE.
       PROCEDURE DIVISION.
       DECLARATIVES.
       BOUND-HANDLER SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       BH-1.
           DISPLAY "CAUGHT"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-1.
       >>TURN EC-ALL CHECKING OFF
           IF IDX > 0
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
               DISPLAY "IN IF"
               MOVE T-ELT (IDX) TO W
           END-IF
           DISPLAY "DONE"
           STOP RUN.
