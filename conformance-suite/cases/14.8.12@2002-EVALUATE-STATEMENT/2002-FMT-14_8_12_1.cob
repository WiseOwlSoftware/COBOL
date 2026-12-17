      *>--- conformance-case
      *> id: 2002-FMT-14_8_12_1
      *> rules: [2002-FMT-14.8.12.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.12.1 (EVALUATE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 5.
       01 B PIC X VALUE "Y".
       PROCEDURE DIVISION.
           EVALUATE A ALSO B
             WHEN 1 THRU 3 ALSO ANY
               DISPLAY "LOW"
             WHEN 4 THRU 6 ALSO "Y"
               DISPLAY "MID-Y"
             WHEN OTHER
               DISPLAY "OTHER"
           END-EVALUATE
           EVALUATE A
             WHEN NOT 4 THRU 6
               DISPLAY "OUTSIDE"
             WHEN OTHER
               DISPLAY "INSIDE"
           END-EVALUATE
           EVALUATE TRUE
             WHEN A > 7
               DISPLAY "BIG"
             WHEN OTHER
               DISPLAY "SMALL"
           END-EVALUATE
           STOP RUN.
