      *>--- conformance-case
      *> id: 2014-GR-14_9_23_3-8
      *> rules: [2014-GR-14.9.23.3-8, 2014-GR-14.6.12.1.5-T14.118,
      *>    GR-14.9.24.4-8, 2002-GR-14.8.23.3-8]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:14.9.23.3 GR8 (MERGE statement). An output test: the
      *> program must translate and run and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r18 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> GR8: the output procedure "shall not cause the execution of any
      *> MERGE, RELEASE, or the file format of the SORT statement"; "If
      *> this rule is violated, the EC-SORT-MERGE-ACTIVE exception
      *> condition is set to exist and the results of the merge operation
      *> are undefined", so the USE procedure ends the run unit.
      *> A SORT of a table is not the file format: it runs and gives 123.
      *> Then a RELEASE. Fails if the SORT of the table sets the
      *> condition (no 123), or if the RELEASE does not (R).
       >>TURN EC-SORT-MERGE-ACTIVE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G8ACT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
      *> The sequence is named, so no order rests on the native one.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE.
       SPECIAL-NAMES.
           ALPHABET SUITE-SEQUENCE IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IA ASSIGN TO "G8ACTa.dat".
           SELECT IB ASSIGN TO "G8ACTb.dat".
           SELECT OU ASSIGN TO "G8ACTo.dat".
           SELECT SM ASSIGN TO "G8ACTm.tmp".
           SELECT SS ASSIGN TO "G8ACTs.tmp".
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
       WORKING-STORAGE SECTION.
       01 EOF-SW PIC X VALUE "N".
       01 T VALUE "312".
          05 E PIC 9 OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-SORT-MERGE-ACTIVE.
       H-P.
           DISPLAY "ACTIVE".
           STOP RUN.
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
           RETURN SM AT END GO TO OP-X
           END-RETURN.
           DISPLAY SM-REC.
           SORT E ON ASCENDING KEY E.
           DISPLAY T.
           RELEASE SS-REC.
           DISPLAY "R".
           PERFORM UNTIL EOF-SW = "Y"
               RETURN SM AT END MOVE "Y" TO EOF-SW
               NOT AT END DISPLAY SM-REC
               END-RETURN
           END-PERFORM.
       OP-X.
           CONTINUE.
