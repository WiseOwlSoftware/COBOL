      *>--- conformance-case
      *> id: 2014-GR-14_9_23_3-8-4
      *> rules: [2014-GR-14.9.23.3-8, 2014-GR-14.6.12.1.5-T14.118]
      *> accept: [2014]
      *> requires: [2014-A.3-40, 2014-A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:14.9.23.3 GR8 (MERGE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r18 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> portable: unverified
       >>TURN EC-SORT-MERGE-ACTIVE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G8PFM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
      *> The sequence is named, so no order rests on the native one.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE.
       SPECIAL-NAMES.
           ALPHABET SUITE-SEQUENCE IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IA ASSIGN TO "G8PFMa.dat".
           SELECT IB ASSIGN TO "G8PFMb.dat".
           SELECT OU ASSIGN TO "G8PFMo.dat".
           SELECT SM ASSIGN TO "G8PFMm.tmp".
           SELECT SS ASSIGN TO "G8PFMs.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD IA.
       01 IA-REC PIC XX.
       FD IB.
       01 IB-REC PIC XX.
       FD OU.
       01 OU-REC PIC XX.
       SD SM.
       01 SM-REC PIC XX.
       SD SS.
       01 SS-REC PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-SORT-MERGE-ACTIVE.
       H-P.
           DISPLAY "ACTIVE".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT IA IB.
           MOVE "AA" TO IA-REC. WRITE IA-REC.
           MOVE "BB" TO IB-REC. WRITE IB-REC.
           CLOSE IA IB.
           MERGE SM ASCENDING KEY SM-REC USING IA IB
               OUTPUT PROCEDURE OP.
           DISPLAY "DONE".
           STOP RUN.
       OP SECTION.
       OP-P.
           RETURN SM AT END DISPLAY "END"
               NOT AT END DISPLAY SM-REC
           END-RETURN.
           PERFORM OUTSIDE-P.
           DISPLAY "BACK".
       OUTSIDE SECTION.
       OUTSIDE-P.
           MERGE SS ASCENDING KEY SS-REC USING IA IB GIVING OU.
           DISPLAY "M".
