      *>--- conformance-case
      *> id: 2002-GR-6_2_4-p4
      *> rules: [2002-GR-6.2.4-p4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.2.4 p4 (Fixed-form reference format). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000010 IDENTIFICATION DIVISION.
000020 PROGRAM-ID. CONTSP.
000030 PROCEDURE DIVISION.
000040     DISPLAY
000050     "ABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJ          
000060-    "XY"
000070     STOP RUN.
