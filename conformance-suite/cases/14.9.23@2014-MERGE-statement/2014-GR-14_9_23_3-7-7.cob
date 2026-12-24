      *>--- conformance-case
      *> id: 2014-GR-14_9_23_3-7-7
      *> rules: [2014-GR-14.9.23.3-7]
      *> accept: [2014]
      *> requires: [2014-A.4.6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.23.3 GR7 (MERGE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r18 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> portable: unverified
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G7IGN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LA ASSIGN TO "G7IGNa.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS LA-ST.
           SELECT IA ASSIGN TO "G7IGNa.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH READ ONLY
               FILE STATUS IS IA-ST.
           SELECT IB ASSIGN TO "G7IGNb.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS IB-ST.
           SELECT SM ASSIGN TO "G7IGNs.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD LA.
       01 LA-REC PIC X(2).
       FD IA.
       01 IA-REC PIC X(2).
       FD IB.
       01 IB-REC PIC X(2).
       SD SM.
       01 SM-REC PIC X(2).
       WORKING-STORAGE SECTION.
       01 LA-ST PIC XX.
       01 IA-ST PIC XX.
       01 IB-ST PIC XX.
       01 EOF-SW PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT LA.
           MOVE "A1" TO LA-REC. WRITE LA-REC.
           MOVE "C3" TO LA-REC. WRITE LA-REC.
           CLOSE LA.
           OPEN OUTPUT IB.
           MOVE "B2" TO IB-REC. WRITE IB-REC.
           CLOSE IB.
           OPEN INPUT LA.
           READ LA WITH LOCK END-READ.
           DISPLAY "LOCK=" LA-ST.
           OPEN INPUT IA.
           READ IA END-READ.
           DISPLAY "PLAIN-READ=" IA-ST.
           CLOSE IA.
           MERGE SM ASCENDING KEY SM-REC USING IA IB
               OUTPUT PROCEDURE OP.
           DISPLAY "AFTER=" IA-ST.
           CLOSE LA.
           STOP RUN.
       OP.
           PERFORM UNTIL EOF-SW = "Y"
               RETURN SM AT END MOVE "Y" TO EOF-SW
               NOT AT END DISPLAY SM-REC
               END-RETURN
           END-PERFORM.
