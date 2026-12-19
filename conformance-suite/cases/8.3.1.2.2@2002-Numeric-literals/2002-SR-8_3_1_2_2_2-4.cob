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
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: Line
      *> 9 DISPLAY X and line 11 DISPLAY Y show unedited numeric items,
      *> which the suite forbids; per 14.9.11.4 GR1 their device form is
      *> the implementor's. Display edited items instead; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLTZERO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9V9 VALUE 7.7.
       01 Y PIC 9V9 VALUE 0.
       01 ED-X PIC 9.9.
       01 ED-Y PIC 9.9.
       PROCEDURE DIVISION.
           MOVE 0.0E0 TO X
           MOVE X TO ED-X
           DISPLAY ED-X
           COMPUTE Y = 2.5 + 0.0E+00
           MOVE Y TO ED-Y
           DISPLAY ED-Y
           IF +0.0E+0 = ZERO
               DISPLAY "ZERO"
           ELSE
               DISPLAY "NONZERO"
           END-IF
           STOP RUN.
