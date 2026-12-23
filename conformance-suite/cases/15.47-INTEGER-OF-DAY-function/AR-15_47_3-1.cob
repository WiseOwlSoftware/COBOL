      *>--- conformance-case
      *> id: AR-15_47_3-1
      *> rules: [AR-15.47.3-1, RV-15.6-T21.41, 2014-RV-15.6-T22.37,
      *>    2014-AR-15.43.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:15.47.3 AR1 (INTEGER-OF-DAY function). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IODTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-RESULT     PIC 9(7).
       01  WS-ARG        PIC 9(7).
       01  WS-RESULT-E PIC ZZZZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION INTEGER-OF-DAY (1601001) TO WS-RESULT
           MOVE WS-RESULT TO WS-RESULT-E
           DISPLAY WS-RESULT-E
           MOVE FUNCTION INTEGER-OF-DAY (1601365) TO WS-RESULT
           MOVE WS-RESULT TO WS-RESULT-E
           DISPLAY WS-RESULT-E
           MOVE FUNCTION INTEGER-OF-DAY (1602001) TO WS-RESULT
           MOVE WS-RESULT TO WS-RESULT-E
           DISPLAY WS-RESULT-E
           COMPUTE WS-ARG = (1604 * 1000) + 366
           MOVE FUNCTION INTEGER-OF-DAY (WS-ARG) TO WS-RESULT
           MOVE WS-RESULT TO WS-RESULT-E
           DISPLAY WS-RESULT-E
           IF FUNCTION INTEGER-OF-DAY (2000060) =
              FUNCTION INTEGER-OF-DATE (20000229)
               DISPLAY "MATCH"
           ELSE
               DISPLAY "NO MATCH"
           END-IF
           STOP RUN.
