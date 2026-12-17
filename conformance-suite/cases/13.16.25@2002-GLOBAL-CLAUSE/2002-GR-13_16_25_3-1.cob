      *>--- conformance-case
      *> id: 2002-GR-13_16_25_3-1
      *> rules: [2002-GR-13.16.25.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.25.3 GR1 (GLOBAL clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC GLOBAL.
          05 FLD PIC X(3) VALUE "ABC".
             88 FLD-OK VALUE "ABC".
       PROCEDURE DIVISION.
           CALL "INNER"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       PROCEDURE DIVISION.
           DISPLAY FLD
           IF FLD-OK
               DISPLAY "OK"
           END-IF
           EXIT PROGRAM.
       END PROGRAM INNER.
       END PROGRAM OUTER.
