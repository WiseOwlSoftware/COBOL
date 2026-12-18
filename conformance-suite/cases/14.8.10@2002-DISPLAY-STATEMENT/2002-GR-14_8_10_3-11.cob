      *>--- conformance-case
      *> id: 2002-GR-14_8_10_3-11
      *> rules: [2002-GR-14.8.10.3-11]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.10.3 GR11 (DISPLAY statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLPOS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TXT            PIC X(2) VALUE "AB".
       SCREEN SECTION.
       01  SCR.
           05  LINE 1 COLUMN 3 PIC X(2) FROM TXT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY SCR
           DISPLAY "DONE"
           STOP RUN.
