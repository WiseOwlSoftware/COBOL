      *>--- conformance-case
      *> id: 1985-FMT-VI_6_26_2
      *> rules: [1985-FMT-VI.6.26.2, 2014-FMT-14.9.40.1,
      *>    1985-GR-VI.6.26.4-1, 2002-FMT-14.8.40.1]
      *> accept: [85, 2002, 2014]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.26.2 (THE SUBTRACT STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 2.
       01 B PIC 9 VALUE 3.
       01 C PIC 99 VALUE 10.
       01 D PIC 99 VALUE 0.
       01 E PIC 9 VALUE 0.
       01 G1.
          05 X PIC 99 VALUE 3.
          05 Y PIC 99 VALUE 2.
          05 W PIC 99 VALUE 1.
       01 G2.
          05 X PIC 99 VALUE 10.
          05 Y PIC 99 VALUE 30.
          05 V PIC 99 VALUE 7.
       01  C-E PIC Z9.
       01  B-E PIC X.
       01  D-E PIC Z9.
       01  E-E PIC X.
       PROCEDURE DIVISION.
       P1.
           SUBTRACT A B FROM C
               NOT ON SIZE ERROR DISPLAY "NO SIZE ERROR"
           END-SUBTRACT.
           MOVE C TO C-E
           DISPLAY C-E.
           SUBTRACT -9 FROM B
               ON SIZE ERROR DISPLAY "SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "NO SIZE ERROR"
           END-SUBTRACT.
           MOVE B TO B-E
           DISPLAY B-E.
           SUBTRACT 1.5 FROM 10 GIVING D E ROUNDED.
           MOVE D TO D-E
           MOVE E TO E-E
           DISPLAY D-E " " E-E.
           SUBTRACT A 1 FROM C GIVING D.
           MOVE D TO D-E
           DISPLAY D-E.
           SUBTRACT CORRESPONDING G1 FROM G2 ROUNDED
               ON SIZE ERROR DISPLAY "SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "CORR OK"
           END-SUBTRACT.
           DISPLAY G2.
           SUBTRACT CORR G1 FROM G2.
           DISPLAY G2.
           STOP RUN.
