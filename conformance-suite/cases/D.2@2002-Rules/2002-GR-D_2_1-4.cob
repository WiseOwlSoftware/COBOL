      *>--- conformance-case
      *> id: 2002-GR-D_2_1-4
      *> rules: [2002-GR-D.2.1-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:D.2.1 GR4 (?). An output test: the program must translate
      *> and run at 2002 and DISPLAY exactly the lines its .out holds,
      *> the outcome the rule requires. Placed from the confirmation
      *> pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. ARMWORD.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 ԱՐՓ PIC X(2) VALUE "OK".
000600 PROCEDURE DIVISION.
000700     DISPLAY արփ
000800     STOP RUN.
