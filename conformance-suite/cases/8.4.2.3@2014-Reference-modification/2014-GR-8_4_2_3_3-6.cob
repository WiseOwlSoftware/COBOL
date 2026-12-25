      *>--- conformance-case
      *> id: 2014-GR-8_4_2_3_3-6
      *> rules: [2014-GR-8.4.2.3.3-6, GR-8.4.3.3.4-6,
      *>    2002-GR-8.4.2.3.3-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:8.4.2.3.3 GR6 (Reference-modification). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r6 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> A MOVE to a slice of the whole item aligns at the left and
      *> edits nothing: J has no JUSTIFIED clause, and A, B and C take
      *> the characters without the B or the Z of the PICTURE (GR6,
      *> GR6a, b, c). NN (1:3) is national: 005 is compared with "5  "
      *> as characters, and is not equal. G is alphanumeric, so the
      *> digits of SN go there without its sign.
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
           IF NE = N"ABCD "
              DISPLAY "B=NOT EDITED"
           ELSE
              DISPLAY "B=EDITED"
           END-IF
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
