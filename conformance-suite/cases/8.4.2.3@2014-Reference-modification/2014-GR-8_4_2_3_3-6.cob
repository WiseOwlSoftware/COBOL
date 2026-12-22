      *>--- conformance-case
      *> id: 2014-GR-8_4_2_3_3-6
      *> rules: [2014-GR-8.4.2.3.3-6]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.4.2.3.3 GR6 (Reference-modification). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r6 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S9GR6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 J   PIC X(5) JUSTIFIED RIGHT.
       01 AE  PIC XXBXX.
       01 NE  PIC NNBNN USAGE NATIONAL.
       01 ED  PIC ZZ9.
       01 NN  PIC 9(3) USAGE NATIONAL VALUE 5.
       01 G.
          05 G1 PIC X(4).
       01 SN  PIC S9(4) VALUE -2468.
       PROCEDURE DIVISION.
       MAIN.
           MOVE SPACES TO J
           MOVE "A" TO J(1:3)
           DISPLAY "J=[" J "]"
           MOVE "ABCD" TO AE(1:5)
           DISPLAY "A=[" AE "]"
           MOVE N"ABCD" TO NE(1:5)
           DISPLAY "B=[" NE "]"
           MOVE "X1" TO ED(1:3)
           DISPLAY "C=[" ED "]"
           IF NN(1:3) = 5
              DISPLAY "N=NUMERIC"
           ELSE
              DISPLAY "N=NATIONAL"
           END-IF
           MOVE SN TO G(1:4)
           DISPLAY "G=[" G "]"
           STOP RUN.
