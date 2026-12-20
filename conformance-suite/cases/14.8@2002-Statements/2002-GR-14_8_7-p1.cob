      *>--- conformance-case
      *> id: 2002-GR-14_8_7-p1
      *> rules: [2002-GR-14.8.7-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.7 p1 (Statements). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CMPT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 99 VALUE 3.
       01 B PIC 99 VALUE 4.
       01 X PIC 99.
       01 Y PIC 99.
       01  X-E PIC Z9.
       01  Y-E PIC Z9.
       PROCEDURE DIVISION.
           COMPUTE X Y = A * B + 1.
           MOVE X TO X-E
           DISPLAY X-E.
           MOVE Y TO Y-E
           DISPLAY Y-E.
           STOP RUN.
