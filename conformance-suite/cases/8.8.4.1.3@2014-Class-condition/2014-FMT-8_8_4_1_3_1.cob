      *>--- conformance-case
      *> id: 2014-FMT-8_8_4_1_3_1
      *> rules: [2014-FMT-8.8.4.1.3.1]
      *> accept: [2014]
      *> requires: [2014-A.3-11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.8.4.1.3.1 (Class condition). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOIS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D USAGE FLOAT-BINARY-64 VALUE 1.5.
       01 N PIC 9 VALUE 9.
       01 X PIC X(2) VALUE "AB".
       PROCEDURE DIVISION.
       P-1.
           IF X ALPHABETIC-UPPER DISPLAY "1T".
           IF X NOT ALPHABETIC-LOWER DISPLAY "2T".
           IF X NOT BOOLEAN DISPLAY "3T".
           IF N FARTHEST-FROM-ZERO DISPLAY "4T".
           IF N NOT NEAREST-TO-ZERO DISPLAY "5T".
           IF D NOT FLOAT-INFINITY DISPLAY "6T".
           IF D NOT FLOAT-NOT-A-NUMBER DISPLAY "7T".
           IF D NOT FLOAT-NOT-A-NUMBER-QUIET DISPLAY "8T".
           IF D NOT FLOAT-NOT-A-NUMBER-SIGNALING DISPLAY "9T".
           IF D IN-ARITHMETIC-RANGE DISPLAY "10T".
           STOP RUN.
