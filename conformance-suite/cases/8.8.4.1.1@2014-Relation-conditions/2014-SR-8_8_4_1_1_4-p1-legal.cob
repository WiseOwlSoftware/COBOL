      *>--- conformance-case
      *> id: 2014-SR-8_8_4_1_1_4-p1-legal
      *> rules: [2014-SR-8.8.4.1.1.4-p1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.8.4.1.1.4 p1 (Relation conditions). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r29 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTARMS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NN PIC 9(3) USAGE NATIONAL VALUE 123.
       01 ND PIC 9(3) USAGE DISPLAY VALUE 123.
       01 NAT PIC N(3) VALUE N"123".
       01 ANX PIC X(3) VALUE "123".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF NN = NAT DISPLAY "A T" ELSE DISPLAY "A F".
           IF NN = ANX DISPLAY "B T" ELSE DISPLAY "B F".
           IF ND = NAT DISPLAY "C T" ELSE DISPLAY "C F".
           IF 123 = NAT DISPLAY "D T" ELSE DISPLAY "D F".
           IF ND = "123" DISPLAY "E T" ELSE DISPLAY "E F".
           IF NN = N"124" DISPLAY "F T" ELSE DISPLAY "F F".
           STOP RUN.
