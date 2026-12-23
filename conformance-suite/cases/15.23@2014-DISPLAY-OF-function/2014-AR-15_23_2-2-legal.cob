      *>--- conformance-case
      *> id: 2014-AR-15_23_2-2-legal
      *> rules: [2014-AR-15.23.2-2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.23.2 AR2 (DISPLAY-OF function). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r43 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DSPACC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NN PIC N(3) VALUE N"ABC".
       01 AQ PIC X VALUE "?".
       01 AZ PIC A VALUE "Z".
       01 R PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION DISPLAY-OF (NN, AQ) TO R
           DISPLAY "X " R
           MOVE FUNCTION DISPLAY-OF (NN, AZ) TO R
           DISPLAY "A " R
           STOP RUN.
