      *>--- conformance-case
      *> id: 2002-GR-6_4-6
      *> rules: [2002-GR-6.4-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.4 GR6 (Reference format). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000010 IDENTIFICATION DIVISION.
000020 PROGRAM-ID. GR6TEST.
000030 PROCEDURE DIVISION.
SEQ001     DISPLAY "AB"
ABCDEF     DISPLAY "CD".
000060     STOP RUN.
