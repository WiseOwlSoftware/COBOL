      *>--- conformance-case
      *> id: 2002-GR-8_4_5_1_1-p1
      *> rules: [2002-GR-8.4.5.1.1-p1, 2014-GR-8.4.5.1.1-p1,
      *>    GR-8.4.6.2.2-p1, 2002-SR-13.16.61.2-4, 2014-SR-13.18.63.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.4.5.1.1 p1 (Local and global names). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC GLOBAL.
          05 FLD PIC X(3) VALUE "ABC".
             88 IS-ABC VALUE "ABC".
       PROCEDURE DIVISION.
           CALL "INNER"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       PROCEDURE DIVISION.
           DISPLAY FLD
           IF IS-ABC
              DISPLAY "YES"
           END-IF
           EXIT PROGRAM.
       END PROGRAM INNER.
       END PROGRAM OUTER.
