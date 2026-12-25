      *>--- conformance-case
      *> id: 2014-GR-14_9_23_3-8-3
      *> rules: [2014-GR-14.9.23.3-8, GR-14.9.24.4-8,
      *>    2002-GR-14.8.23.3-8]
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
      *> Here a RELEASE in a declarative that runs in the range of the
      *> output procedure. Fails if the condition is not set to exist
      *> (END-NF).
       >>TURN EC-SORT-MERGE-ACTIVE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G8DCL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
      *> The sequence is named, so no order rests on the native one.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE.
       SPECIAL-NAMES.
           ALPHABET SUITE-SEQUENCE IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IA ASSIGN TO "G8DCLa.dat".
           SELECT IB ASSIGN TO "G8DCLb.dat".
           SELECT NF ASSIGN TO "G8DCLn.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK
               FILE STATUS IS NF-ST.
           SELECT SM ASSIGN TO "G8DCLm.tmp".
           SELECT SS ASSIGN TO "G8DCLs.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD IA.
       01 IA-REC PIC XX.
       FD IB.
       01 IB-REC PIC XX.
       FD NF.
       01 NF-REC PIC XX.
       SD SM.
       01 SM-REC PIC XX.
       SD SS.
       01 SS-REC PIC XX.
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4) VALUE 7.
       01 NF-ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-SORT-MERGE-ACTIVE.
       H-P.
           DISPLAY "ACTIVE".
           STOP RUN.
       N SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON NF.
       N-P.
           DISPLAY "USE-NF=" NF-ST.
           RELEASE SS-REC.
           DISPLAY "END-NF".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT IA IB NF.
           MOVE "AA" TO IA-REC. WRITE IA-REC.
           MOVE "BB" TO IB-REC. WRITE IB-REC.
           CLOSE IA IB NF.
           OPEN INPUT NF.
           MERGE SM ASCENDING KEY SM-REC USING IA IB
               OUTPUT PROCEDURE OP.
           CLOSE NF.
           DISPLAY "DONE".
           STOP RUN.
       OP SECTION.
       OP-P.
           RETURN SM AT END DISPLAY "END"
               NOT AT END DISPLAY SM-REC
           END-RETURN.
           READ NF.
           DISPLAY "AFTER-READ".
       NEVER SECTION.
       NEVER-P.
           SORT SS ASCENDING KEY SS-REC
               INPUT PROCEDURE NEVER-IN GIVING IA.
       NEVER-IN SECTION.
       NEVER-IN-P.
           RELEASE SS-REC.
