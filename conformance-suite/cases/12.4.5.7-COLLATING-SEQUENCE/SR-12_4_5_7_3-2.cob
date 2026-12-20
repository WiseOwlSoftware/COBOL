      *>--- conformance-case
      *> id: SR-12_4_5_7_3-2
      *> rules: [SR-12.4.5.7.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.4.5.7.3 SR2 (COLLATING SEQUENCE clause). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATCOLL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. TESTER
           PROGRAM COLLATING SEQUENCE FOR NATIONAL IS NAT-SEQ.
       SPECIAL-NAMES.
           ALPHABET NAT-SEQ FOR NATIONAL IS N"B" N"A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC N VALUE N"B".
       01 N2 PIC N VALUE N"A".
       PROCEDURE DIVISION.
           IF N1 < N2
               DISPLAY "B-BEFORE-A"
           ELSE
               DISPLAY "A-BEFORE-B"
           END-IF
           IF N2 > N1
               DISPLAY "A-AFTER-B"
           ELSE
               DISPLAY "A-NOT-AFTER-B"
           END-IF
           STOP RUN.
