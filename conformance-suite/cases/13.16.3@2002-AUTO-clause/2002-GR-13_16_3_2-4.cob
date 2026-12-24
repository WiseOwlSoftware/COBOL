      *>--- conformance-case
      *> id: 2002-GR-13_16_3_2-4
      *> rules: [2002-GR-13.16.3.2-4]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:13.16.3.2 GR4 (AUTO clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> Does the 2002 text define any batch-observable effect of AUTO
      *> (e.g. on ACCEPT of a screen with no terminal input), and is the
      *> SCREEN SECTION a required or optional feature at 2002? Placed
      *> from the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. AUTOTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A           PIC X(3) VALUE "ABC".
       01  WS-B           PIC X(3) VALUE "XYZ".
       SCREEN SECTION.
       01  SCR.
           05  LINE 1 COLUMN 1 PIC X(3) USING WS-A AUTO.
           05  LINE 1 COLUMN 5 PIC X(3) USING WS-B.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-A
           DISPLAY WS-B
           STOP RUN.
