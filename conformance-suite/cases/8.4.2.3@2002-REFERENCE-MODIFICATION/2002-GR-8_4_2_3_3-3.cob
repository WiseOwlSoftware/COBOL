      *>--- conformance-case
      *> id: 2002-GR-8_4_2_3_3-3
      *> rules: [2002-GR-8.4.2.3.3-3, 2014-GR-8.4.2.3.3-3]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.3.3 GR3 (Reference-modification). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RMNAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC 9(5) USAGE NATIONAL VALUE 12345.
       01 X1 PIC N(3).
       01 X2 PIC N(1).
       PROCEDURE DIVISION.
           MOVE N1(2:3) TO X1
           IF X1 = N"234"
               DISPLAY "OK1"
           ELSE
               DISPLAY "BAD1"
           END-IF
           MOVE N1(5:1) TO X2
           IF X2 = N"5"
               DISPLAY "OK2"
           ELSE
               DISPLAY "BAD2"
           END-IF
           STOP RUN.
