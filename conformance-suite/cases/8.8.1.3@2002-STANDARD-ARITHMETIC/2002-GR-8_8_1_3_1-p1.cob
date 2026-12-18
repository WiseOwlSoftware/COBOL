      *>--- conformance-case
      *> id: 2002-GR-8_8_1_3_1-p1
      *> rules: [2002-GR-8.8.1.3.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.1.3.1 p1 (Standard arithmetic). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STDARITH.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R  PIC S9V9.
       01 RE PIC -9.9.
       01 W  PIC S9V9(5).
       01 WE PIC -9.99999.
       PROCEDURE DIVISION.
           COMPUTE R = (2 - 5) * 1.5
           MOVE R TO RE
           DISPLAY RE
           COMPUTE R = 3 - 3
           MOVE R TO RE
           DISPLAY RE
           COMPUTE W = (0.1 + 0.2) * 10 - 3
           MOVE W TO WE
           DISPLAY WE
           IF (0.1 + 0.2) * 10 - 3 = 0
               DISPLAY "ZERO"
           ELSE
               DISPLAY "NONZERO"
           END-IF
           STOP RUN.
