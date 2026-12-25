      *>--- conformance-case
      *> id: RV-15_99_3-2
      *> rules: [RV-15.99.3-2, RV-15.99.1-p2, RV-15.99.1-p1,
      *>    RV-15.6-T21.93, 2014-RV-15.6-T22.86, 2014-FMT-15.92.1,
      *>    2014-RV-15.92.2-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:15.99.3 RV2 (WHEN-COMPILED function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-OUTER PIC X(21) GLOBAL.
       PROCEDURE DIVISION.
           MOVE FUNCTION WHEN-COMPILED TO WS-OUTER
           IF FUNCTION LENGTH (FUNCTION WHEN-COMPILED) = 21
               DISPLAY "LEN 21"
           ELSE
               DISPLAY "LEN OTHER"
           END-IF
           CALL "INNERPROG"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERPROG.
       PROCEDURE DIVISION.
           IF FUNCTION WHEN-COMPILED = WS-OUTER
               DISPLAY "SAME"
           ELSE
               DISPLAY "DIFFERENT"
           END-IF
           GOBACK.
       END PROGRAM INNERPROG.
       END PROGRAM OUTERPROG.
