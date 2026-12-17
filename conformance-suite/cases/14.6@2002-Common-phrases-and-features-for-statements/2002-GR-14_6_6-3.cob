      *>--- conformance-case
      *> id: 2002-GR-14_6_6-3
      *> rules: [2002-GR-14.6.6-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.6.6 GR3 (Common phrases and features for statements).
      *> An output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ARSTD.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9V99.
       01 E PIC 9.99.
       PROCEDURE DIVISION.
           COMPUTE R ROUNDED = 0.004 + 0.004
           MOVE R TO E
           DISPLAY E
           COMPUTE R = 0.004 + 0.004
           MOVE R TO E
           DISPLAY E
           STOP RUN.
