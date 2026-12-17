      *>--- conformance-case
      *> id: 2002-FMT-14_8_8_1
      *> rules: [2002-FMT-14.8.8.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.8.1 (CONTINUE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONTTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF X = 1
               CONTINUE
           ELSE
               DISPLAY "NO"
           END-IF
           DISPLAY "A"
           CONTINUE
           DISPLAY "B"
           STOP RUN.
