      *>--- conformance-case
      *> id: 2002-GR-D_1-1
      *> rules: [2002-GR-D.1-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:D.1 GR1 (?). An output test: the program must translate
      *> and run at 2002 and DISPLAY exactly the lines its .out holds,
      *> the outcome the rule requires. Placed from the confirmation
      *> pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LETTERS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  AbcXyz          PIC X(5) VALUE "HELLO".
       01  Qrst-Uvw        PIC 99 VALUE 3.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 4 TO qrst-uvw
           DISPLAY abcxyz
           DISPLAY ABCXYZ (1:4)
           DISPLAY QRST-UVW
           STOP RUN.
