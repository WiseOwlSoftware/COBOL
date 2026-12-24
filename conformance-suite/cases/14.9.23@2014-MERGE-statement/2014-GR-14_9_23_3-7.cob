      *>--- conformance-case
      *> id: 2014-GR-14_9_23_3-7
      *> rules: [2014-GR-14.9.23.3-7]
      *> accept: [2014]
      *> requires: [2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.23.3 GR7 (MERGE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r18 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SORT-MERGE-RELEASE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G7REL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT WA ASSIGN TO "G7RELa.dat".
           SELECT IA ASSIGN TO "G7RELa.dat".
           SELECT IB ASSIGN TO "G7RELb.dat".
           SELECT OU ASSIGN TO "G7RELo.dat".
           SELECT SM ASSIGN TO "G7RELs.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD WA RECORD IS VARYING IN SIZE FROM 1 TO 6 CHARACTERS
           DEPENDING ON LW.
       01 WA-REC PIC X(6).
       FD IA RECORD IS VARYING IN SIZE FROM 3 TO 6 CHARACTERS.
       01 IA-REC PIC X(6).
       FD IB RECORD IS VARYING IN SIZE FROM 3 TO 6 CHARACTERS.
       01 IB-REC PIC X(6).
       FD OU RECORD IS VARYING IN SIZE FROM 3 TO 6 CHARACTERS.
       01 OU-REC PIC X(6).
       SD SM RECORD IS VARYING IN SIZE FROM 3 TO 6 CHARACTERS.
       01 SM-REC.
          05 SM-K PIC XX.
          05 SM-D PIC X(4).
       WORKING-STORAGE SECTION.
       01 LW PIC 9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-SORT-MERGE-RELEASE.
       H-P.
           DISPLAY "RELEASE-EC".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT WA.
           MOVE 2 TO LW. MOVE "AA" TO WA-REC. WRITE WA-REC.
           CLOSE WA.
           OPEN OUTPUT IB.
           MOVE "BBBB" TO IB-REC. WRITE IB-REC.
           CLOSE IB.
           MERGE SM ASCENDING KEY SM-K USING IA IB GIVING OU.
           DISPLAY "AFTER".
           STOP RUN.
