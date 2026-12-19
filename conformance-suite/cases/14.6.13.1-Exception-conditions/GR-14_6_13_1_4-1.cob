      *>--- conformance-case
      *> id: GR-14_6_13_1_4-1
      *> rules: [GR-14.6.13.1.4-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.13.1.4 GR1 (Exception conditions). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXCOND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 99 VALUE 90.
       01 B PIC 99 VALUE 20.
       01  A-E PIC Z9.
       PROCEDURE DIVISION.
           ADD B TO A
               ON SIZE ERROR DISPLAY "SIZE ERROR"
           END-ADD
           MOVE A TO A-E
           DISPLAY A-E
           ADD 1 TO A
               ON SIZE ERROR DISPLAY "WRONG"
           END-ADD
           MOVE A TO A-E
           DISPLAY A-E
           STOP RUN.
