      *>--- conformance-case
      *> id: 2002-GR-8_5_1_1-p2
      *> rules: [2002-GR-8.5.1.1-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.1.1 p2 (Computer independent data description). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDEPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 PIC X(3) VALUE "ABC".
          05 FILLER PIC X(2) VALUE "-+".
          05 F3 PIC 9(2) VALUE 42.
       01  F3-E PIC Z9.
       PROCEDURE DIVISION.
           DISPLAY REC
           MOVE F3 TO F3-E
           DISPLAY F3-E
           STOP RUN.
