      *>--- conformance-case
      *> id: 2002-SR-8_10-T1_47
      *> rules: [2002-SR-8.10-T1.47]
      *> accept: [2002]
      *> requires: [2002-B.3-4]
      *> source-format: fixed
      *>---
      *> §2002:8.10 Table 1 row 47 (Language fundamentals). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTXSGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SIGNED PIC X(3) VALUE "ABC".
       01 B USAGE BINARY-CHAR SIGNED VALUE -5.
       PROCEDURE DIVISION.
           DISPLAY SIGNED
           ADD 2 TO B
           IF B = -3
               DISPLAY "OK"
           END-IF
           STOP RUN.
