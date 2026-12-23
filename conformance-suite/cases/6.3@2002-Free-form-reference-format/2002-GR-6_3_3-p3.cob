      *>--- conformance-case
      *> id: 2002-GR-6_3_3-p3
      *> rules: [2002-GR-6.3.3-p3, 2014-GR-6.4.3-p3]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.3.3 p3 (Free-form reference format). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>SOURCE FORMAT IS FREE
IDENTIFICATION DIVISION.
PROGRAM-ID. CMTTEST.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  X-X PIC X.
01 X PIC 9 VALUE 1.
PROCEDURE DIVISION.
*> MOVE 5 TO X.
    ADD 1 TO X. *> ADD 1 TO X.
    MOVE X TO X-X
    DISPLAY X-X.
    STOP RUN.
