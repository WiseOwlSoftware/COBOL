      *>--- conformance-case
      *> id: 2002-SR-12_2_6_2-27
      *> rules: [2002-SR-12.2.6.2-27, 2014-SR-12.3.6.2-31,
      *>    2014-FMT-12.3.6.1, SR-12.3.7.3-31]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:12.2.6.2 SR27 (SPECIAL-NAMES paragraph). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR27.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 1.
       01  X-E PIC X.
       PROCEDURE DIVISION.
           DISPLAY "SPECIAL-NAMES EMPTY OK"
           ADD 1 TO X
           MOVE X TO X-E
           DISPLAY X-E
           STOP RUN.
