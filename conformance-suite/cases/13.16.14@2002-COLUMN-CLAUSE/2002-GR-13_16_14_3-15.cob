      *>--- conformance-case
      *> id: 2002-GR-13_16_14_3-15
      *> rules: [2002-GR-13.16.14.3-15]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.14.3 GR15 (COLUMN clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Since screen item positions are observable only on the
      *> terminal, what DISPLAYed line output, if any, does 2002 require
      *> from COLUMN PLUS/MINUS? Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLPLUS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-GAP PIC 9 VALUE 2.
       01  W-COL PIC 99 VALUE 0.
       SCREEN SECTION.
       01  S1.
           05  LINE 1 COLUMN 1 VALUE "AB".
           05  COLUMN PLUS 1 VALUE "CD".
           05  COLUMN PLUS W-GAP VALUE "EF".
           05  COLUMN MINUS 0 VALUE "G".
       PROCEDURE DIVISION.
       MAIN-PARA.
      *    AB OCCUPIES COLUMNS 1-2; PLUS 1 PUTS CD AT COLUMN 3
           COMPUTE W-COL = 2 + 1
           DISPLAY "CD AT " W-COL
      *    CD ENDS AT COLUMN 4; PLUS W-GAP (2) PUTS EF AT COLUMN 6
           COMPUTE W-COL = 4 + W-GAP
           DISPLAY "EF AT " W-COL
           DISPLAY "SCREEN DEFINED"
           STOP RUN.
