      *>--- conformance-case
      *> id: 2002-SR-8_3_1_2_2_2-4
      *> rules: [2002-SR-8.3.1.2.2.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.2.2.2 SR4 (Numeric literals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLTZERO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9V9 VALUE 7.7.
       01 Y PIC 9V9 VALUE 0.
       PROCEDURE DIVISION.
           MOVE 0.0E0 TO X
           DISPLAY X
           COMPUTE Y = 2.5 + 0.0E+00
           DISPLAY Y
           IF +0.0E+0 = ZERO
               DISPLAY "ZERO"
           ELSE
               DISPLAY "NONZERO"
           END-IF
           STOP RUN.
