      *>--- conformance-case
      *> id: 1985-GR-VI_6_2_3-6
      *> rules: [1985-GR-VI.6.2.3-6, 2014-SR-8.8.1.1-7]
      *> accept: [85, 2002, 2014]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.2.3 GR6 (ARITHMETIC EXPRESSIONS). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> "Arithmetic expressions allow the user to combine arithmetic
      *> operations without the restrictions on composite of operands
      *> and/or receiving data items." The operands of the first
      *> statement have a composite of 36 digits, and so have the
      *> receiving items WI and WF of the second: 0.5 / 2 is 0.25, of
      *> which WI takes 0 and WF all. Fails if the limit of 18 digits
      *> is applied to either.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. ARITHEX.
000300 ENVIRONMENT DIVISION.
000400 DATA DIVISION.
000500 WORKING-STORAGE SECTION.
000600 01  BIG-INT   PIC 9(18)  VALUE 1.
000700 01  BIG-FRAC  PIC V9(18) VALUE 0.5.
000800 01  RESULT-ED PIC 9.9.
       01  WI        PIC 9(18).
       01  WF        PIC V9(18).
       01  WI-ED     PIC Z9.
       01  WF-ED     PIC .9(18).
000900 PROCEDURE DIVISION.
001000 MAIN-PARA.
001100     COMPUTE RESULT-ED = BIG-INT + BIG-FRAC.
001200     DISPLAY RESULT-ED.
           COMPUTE WI WF = BIG-FRAC / 2.
           MOVE WI TO WI-ED.
           MOVE WF TO WF-ED.
           DISPLAY "[" WI-ED "][" WF-ED "]".
001300     STOP RUN.
