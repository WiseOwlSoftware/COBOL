      *>--- conformance-case
      *> id: 2014-GR-14_9_23_3-8-4
      *> rules: [2014-GR-14.9.23.3-8, 2014-GR-14.6.12.1.5-T14.118,
      *>    GR-14.9.24.4-8, GR-14.6.13.1.6-T13.143,
      *>    2002-GR-14.8.23.3-8, 2002-GR-14.5.12.1.5-T14.107]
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
      *> Here a MERGE in a paragraph the output procedure performs. It
      *> has files of its own, so nothing else is wrong with it. Fails if
      *> the condition is not set to exist (M).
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
           SELECT IC ASSIGN TO "G8PFMc.dat".
           SELECT ID1 ASSIGN TO "G8PFMd.dat".
           SELECT OU ASSIGN TO "G8PFMo.dat".
           SELECT SM ASSIGN TO "G8PFMm.tmp".
           SELECT SS ASSIGN TO "G8PFMs.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD IA.
       01 IA-REC PIC XX.
       FD IB.
       01 IB-REC PIC XX.
       FD IC.
       01 IC-REC PIC XX.
       FD ID1.
       01 ID1-REC PIC XX.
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
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT IA IB IC ID1.
           MOVE "AA" TO IA-REC. WRITE IA-REC.
           MOVE "BB" TO IB-REC. WRITE IB-REC.
           MOVE "CC" TO IC-REC. WRITE IC-REC.
           MOVE "DD" TO ID1-REC. WRITE ID1-REC.
           CLOSE IA IB IC ID1.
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
           MERGE SS ASCENDING KEY SS-REC USING IC ID1 GIVING OU.
           DISPLAY "M".
