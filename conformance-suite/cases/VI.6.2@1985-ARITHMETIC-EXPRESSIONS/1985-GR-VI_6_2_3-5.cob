      *>--- conformance-case
      *> id: 1985-GR-VI_6_2_3-5
      *> rules: [1985-GR-VI.6.2.3-5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.2.3 GR5 (ARITHMETIC EXPRESSIONS). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Zero raised to 2, a power greater than zero, is no size error:
      *> S becomes 0. Zero raised to -2 and to -1, powers that are not
      *> greater than zero, is the size error, and S keeps the 7.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A    PIC 9 VALUE 4.
       01  Z    PIC 9 VALUE 0.
       01  R    PIC -9.
       01  S    PIC 9 VALUE 7.
       01  S-E PIC X.
       01  N    PIC S9 VALUE -2.
       PROCEDURE DIVISION.
       P1.
           COMPUTE R ROUNDED = A ** 0.5
           DISPLAY R
           COMPUTE S = Z ** 0
               ON SIZE ERROR DISPLAY "SIZE ERROR"
           END-COMPUTE
           MOVE S TO S-E
           DISPLAY S-E
           COMPUTE S = Z ** 2
               ON SIZE ERROR DISPLAY "SIZE ERROR ABOVE ZERO"
           END-COMPUTE
           MOVE S TO S-E
           DISPLAY S-E
           MOVE 7 TO S
           COMPUTE S = Z ** N
               ON SIZE ERROR DISPLAY "SIZE ERROR BELOW ZERO"
           END-COMPUTE
           MOVE S TO S-E
           DISPLAY S-E
           COMPUTE S = Z ** ( - 1 )
               ON SIZE ERROR DISPLAY "SIZE ERROR MINUS ONE"
           END-COMPUTE
           MOVE S TO S-E
           DISPLAY S-E
           STOP RUN.
