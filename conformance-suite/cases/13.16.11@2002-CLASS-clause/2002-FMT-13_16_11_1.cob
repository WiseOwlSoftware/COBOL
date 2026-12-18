      *>--- conformance-case
      *> id: 2002-FMT-13_16_11_1
      *> rules: [2002-FMT-13.16.11.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.11.1 (CLASS clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 F1 PIC X(5) CLASS IS ALPHABETIC.
          05 F2 PIC X(3) CLASS IS ALPHABETIC-UPPER.
       PROCEDURE DIVISION.
           MOVE "AB DE" TO F1
           MOVE "XYZ" TO F2
           DISPLAY F1
           DISPLAY F2
           STOP RUN.
