      *>--- conformance-case
      *> id: 2014-GR-14_9_12_3-4
      *> rules: [2014-GR-14.9.12.3-4, 2002-GR-14.8.12.3-4,
      *>    GR-14.9.13.4-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.9.12.3 GR4 (EVALUATE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r17 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EV4N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9.
       01 A-E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
      *> GR4 a) 5: NOT 2 THRU 4 is subject < 2 OR subject > 4. The
      *> line for 1 fails if the left half is missing, the line for 5
      *> if the right half is, those for 2 and 4 if a bound is out.
           PERFORM VARYING A FROM 1 BY 1 UNTIL A > 5
             MOVE A TO A-E
             EVALUATE A
               WHEN NOT 2 THRU 4 DISPLAY A-E " OUTSIDE"
               WHEN OTHER DISPLAY A-E " INSIDE"
             END-EVALUATE
           END-PERFORM
           STOP RUN.
