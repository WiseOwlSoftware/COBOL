      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1-p9
      *> rules: [2002-GR-14.5.12.1-p9]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1 p9 (Condition handling). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXCFAT.
       >>TURN EC-SIZE CHECKING ON
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 9.
       PROCEDURE DIVISION.
           DISPLAY "START"
           ADD 5 TO N
           DISPLAY "DONE"
           STOP RUN.
