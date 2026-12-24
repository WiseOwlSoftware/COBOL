      *>--- conformance-case
      *> id: 2002-GR-D_2_1-1-2
      *> rules: [2002-GR-D.2.1-1, 2014-GR-B.3.1-T1.1]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:D.2.1 GR1 (?). An output test: the program must translate
      *> and run at 2002 and DISPLAY exactly the lines its .out holds,
      *> the outcome the rule requires. Placed from written and run by
      *> inventory-2002 w4 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LATMAP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XÄY PIC X(2) VALUE "A1".
       01 XĀY PIC X(2) VALUE "A2".
       01 XǺY PIC X(2) VALUE "A3".
       01 XḀY PIC X(2) VALUE "A4".
       01 XẠY PIC X(2) VALUE "A5".
       PROCEDURE DIVISION.
           DISPLAY XäY
           DISPLAY XāY
           DISPLAY XǻY
           DISPLAY XḁY
           DISPLAY XạY
           STOP RUN.
