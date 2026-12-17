      *>--- conformance-case
      *> id: 2002-GR-7_1-3
      *> rules: [2002-GR-7.1-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.1 GR3 (Compiler directing facility). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPLORD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(3) VALUE "AAA".
       01 WS-B PIC X(3) VALUE "BBB".
       PROCEDURE DIVISION.
       REPLACE ==VAL-X== BY ==WS-A==.
           DISPLAY VAL-X.
       REPLACE ==VAL-X== BY ==WS-B==.
           DISPLAY VAL-X.
           STOP RUN.
