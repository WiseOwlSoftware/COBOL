      *>--- conformance-case
      *> id: GR-7_3_25_4-2
      *> rules: [GR-7.3.25.4-2, GR-14.6.13.1.6-T13.1]
      *> accept: {from: 2023}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:7.3.25.4 GR2 (TURN directive). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-ALL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TURNALL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 9.
       01  N-E PIC X.
       PROCEDURE DIVISION.
           ADD 5 TO N
               ON SIZE ERROR DISPLAY "SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "NO SIZE ERROR"
           END-ADD
           IF FUNCTION EXCEPTION-STATUS (1:7) = "EC-SIZE"
               DISPLAY "EC-SIZE CHECKED"
           ELSE
               DISPLAY "EC-SIZE NOT CHECKED"
           END-IF
           MOVE N TO N-E
           DISPLAY N-E
           STOP RUN.
