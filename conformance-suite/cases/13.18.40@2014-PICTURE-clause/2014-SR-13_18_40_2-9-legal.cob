      *>--- conformance-case
      *> id: 2014-SR-13_18_40_2-9-legal
      *> rules: [2014-SR-13.18.40.2-9]
      *> accept: [2014]
      *> requires: [2014-A.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.40.2 SR9 (PICTURE clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r12 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTL40.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 99CR.
       01  B PIC 99DB.
       01  C PIC 9E+9.
       01  D PIC S9.
       01  E PIC 9(31) VALUE 1.
       01  F PIC Z(30)9.
       01  G PIC +9(35).9E+99.
       01  H PIC PP9.
       01  I PIC +99.
       01  J PIC -99.
       01  K PIC $999.
       01  M PIC 9-.
       01  N PIC $$$9.
       01  O PIC ---9.
       01  P PIC **9.
       01  Q PIC ZZ9.
       01  R PIC +++9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE -5 TO A B I J M O R.
           MOVE 5 TO K N P Q.
           DISPLAY "[" A "][" B "][" I "][" J "]".
           DISPLAY "[" K "][" M "][" N "][" O "]".
           DISPLAY "[" P "][" Q "][" R "]".
           STOP RUN.
