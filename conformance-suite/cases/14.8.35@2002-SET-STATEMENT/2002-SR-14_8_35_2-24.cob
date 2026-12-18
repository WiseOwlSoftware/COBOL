      *>--- conformance-case
      *> id: 2002-SR-14_8_35_2-24
      *> rules: [2002-SR-14.8.35.2-24]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.35.2 SR24 (SET statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETUDEF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE MY-LOC IS "C".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A        PIC 9(3) VALUE 12.
       01  WS-B        PIC 9(3) VALUE 30.
       01  WS-SUM      PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "BEFORE SET"
           SET LOCALE USER-DEFAULT TO MY-LOC
           ADD WS-A TO WS-B GIVING WS-SUM
           DISPLAY "AFTER SET"
           DISPLAY WS-SUM
           STOP RUN.
