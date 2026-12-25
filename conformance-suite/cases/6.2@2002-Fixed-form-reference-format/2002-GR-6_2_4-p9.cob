      *>--- conformance-case
      *> id: 2002-GR-6_2_4-p9
      *> rules: [2002-GR-6.2.4-p9, 2014-GR-6.3.4-p9, GR-6.3.5-p8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:6.2.4 p9 (Fixed-form reference format). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WEAK: 6.2.4
      *> p9: if there is no fixed continuation indicator in a line, a
      *> space is implied before the first non-blank character in the
      *> line; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IMPSP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X VALUE 'X'.
       01 B PIC X VALUE 'Y'.
       01 WS-AB PIC X VALUE 'Z'.
       PROCEDURE DIVISION.
           DISPLAY                                                  WS-A
       B.
           STOP RUN.
