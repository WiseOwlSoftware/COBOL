      *>--- conformance-case
      *> id: 2002-SR-C-p1
      *> rules: [2002-SR-C-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:C p1 (?). An output test: the program must translate and
      *> run at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the confirmation pass's
      *> redraft (WEAK original) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. ANNEXC.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 CAFÉ-NAME  PIC X(5) VALUE "ALPHA".
000600 PROCEDURE DIVISION.
000700     DISPLAY CAFÉ-NAME
000800     STOP RUN.
