      *>--- conformance-case
      *> id: 2002-GR-14_8_12_3-4
      *> rules: [2002-GR-14.8.12.3-4, 2014-GR-14.9.12.3-4,
      *>    GR-14.9.13.4-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.12.3 GR4 (EVALUATE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVAL4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 3.
       01 B PIC 9 VALUE 7.
       PROCEDURE DIVISION.
           EVALUATE A ALSO B
             WHEN 1 THRU 2 ALSO ANY
               DISPLAY "W1"
             WHEN NOT 1 THRU 2 ALSO 7
               DISPLAY "W2"
             WHEN 3 ALSO ANY
               DISPLAY "W3"
           END-EVALUATE
           EVALUATE TRUE ALSO A
             WHEN B > 5 ALSO NOT 3
               DISPLAY "X1"
             WHEN B > 5 ALSO ANY
               DISPLAY "X2"
           END-EVALUATE
           EVALUATE A
             WHEN > 2
               DISPLAY "P1"
             WHEN OTHER
               DISPLAY "P2"
           END-EVALUATE
           STOP RUN.
