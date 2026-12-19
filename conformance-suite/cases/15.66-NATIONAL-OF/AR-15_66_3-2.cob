      *>--- conformance-case
      *> id: AR-15_66_3-2
      *> rules: [AR-15.66.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.66.3 AR2 (NATIONAL-OF function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATOF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-SUB PIC N VALUE N"?".
       01 WS-RES PIC N(3).
       PROCEDURE DIVISION.
           MOVE FUNCTION NATIONAL-OF ("ABC" WS-SUB) TO WS-RES
           IF WS-RES = N"ABC"
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "DIFF"
           END-IF
           IF FUNCTION LENGTH (FUNCTION NATIONAL-OF ("ABC" WS-SUB))
              = 3
               DISPLAY "LEN 3"
           ELSE
               DISPLAY "LEN OTHER"
           END-IF
           STOP RUN.
