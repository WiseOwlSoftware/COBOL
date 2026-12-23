      *>--- conformance-case
      *> id: 2014-GR-14_9_44_3-17
      *> rules: [2014-GR-14.9.44.3-17]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.44.3 GR17 (UNSTRING statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r21 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D17.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(5) VALUE "AB,CD".
       01 R1 PIC XX.
       01 R2 PIC XX.
       PROCEDURE DIVISION.
       P0.
           UNSTRING S DELIMITED BY "," INTO R1 R2
               NOT ON OVERFLOW
                   DISPLAY "NOT ARM"
                   GO TO P2
           END-UNSTRING
           DISPLAY "NOT REACHED".
       P1.
           DISPLAY "P1 NOT REACHED".
       P2.
           DISPLAY "P2 [" R1 R2 "]"
           STOP RUN.
