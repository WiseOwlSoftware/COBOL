      *>--- conformance-case
      *> id: 2014-SR-14_9_2_2-6-2
      *> rules: [2014-SR-14.9.2.2-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.2.2 SR6 (ADD statement). A refusal: the rule forbids
      *> line 12 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL1757 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r16 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDS6B.
      *> Refused (COBOL1757): bit groups are not in the list of SR6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 GROUP-USAGE BIT.
          05 P PIC 1(4).
       01 B2 GROUP-USAGE BIT.
          05 P PIC 1(4).
       PROCEDURE DIVISION.
       MAIN-P.
           ADD CORRESPONDING B1 TO B2.
           STOP RUN.
