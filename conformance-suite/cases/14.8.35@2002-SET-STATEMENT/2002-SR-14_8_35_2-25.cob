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
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> SR25: Locale-name-1 shall be specified in the LOCALE clause of
      *> the SPECIAL-NAMES paragraph; MY-LOC is so specified, but the
      *> test DISPLAYs unedited numeric WS-COUNT; by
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
       01 WS-EDIT PIC Z9.
       PROCEDURE DIVISION.
           DISPLAY "BEFORE SET"
           SET LOCALE LC_ALL TO MY-LOC
           ADD 1 TO WS-COUNT
           MOVE WS-COUNT TO WS-EDIT
           DISPLAY "AFTER SET " WS-EDIT
           STOP RUN.
