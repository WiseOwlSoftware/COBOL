      *>--- conformance-case
      *> id: 2002-SR-14_8_35_2-25
      *> rules: [2002-SR-14.8.35.2-25]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.35.2 SR25 (SET statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETLOC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE MY-LOC IS "C".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-COUNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
           DISPLAY "BEFORE SET"
           SET LOCALE LC_ALL TO MY-LOC
           ADD 1 TO WS-COUNT
           DISPLAY "AFTER SET " WS-COUNT
           STOP RUN.
