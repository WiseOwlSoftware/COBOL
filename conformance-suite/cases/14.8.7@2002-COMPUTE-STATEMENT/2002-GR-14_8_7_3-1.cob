      *>--- conformance-case
      *> id: 2002-GR-14_8_7_3-1
      *> rules: [2002-GR-14.8.7.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.7.3 GR1 (COMPUTE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CMPLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9V99 VALUE 1.25.
       01 X PIC 9V9.
       01 E PIC 9.9.
       PROCEDURE DIVISION.
           COMPUTE X ROUNDED = 1.25
           MOVE X TO E
           DISPLAY E
           COMPUTE X = 1.29
           MOVE X TO E
           DISPLAY E
           COMPUTE X ROUNDED = W
           MOVE X TO E
           DISPLAY E
           STOP RUN.
