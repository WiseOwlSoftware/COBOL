      *>--- conformance-case
      *> id: 2014-GR-14_9_23_3-7-2
      *> rules: [2014-GR-14.9.23.3-7]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.23.3 GR7 (MERGE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r18 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G7SIZE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IA ASSIGN TO "G7SIZEa.dat".
           SELECT IB ASSIGN TO "G7SIZEb.dat".
           SELECT OU ASSIGN TO "G7SIZEo.dat".
           SELECT SM ASSIGN TO "G7SIZEs.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD IA RECORD IS VARYING IN SIZE FROM 3 TO 6 CHARACTERS
           DEPENDING ON LA.
       01 IA-REC PIC X(6).
       FD IB RECORD IS VARYING IN SIZE FROM 3 TO 6 CHARACTERS
           DEPENDING ON LB.
       01 IB-REC PIC X(6).
       FD OU RECORD IS VARYING IN SIZE FROM 3 TO 6 CHARACTERS
           DEPENDING ON LO.
       01 OU-REC PIC X(6).
       SD SM RECORD IS VARYING IN SIZE FROM 3 TO 6 CHARACTERS
           DEPENDING ON LS.
       01 SM-REC.
          05 SM-K PIC XX.
          05 SM-D PIC X(4).
       WORKING-STORAGE SECTION.
       01 LA PIC 9.
       01 LB PIC 9.
       01 LO PIC 9.
       01 LS PIC 9 VALUE 6.
       01 I PIC 9.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT IA IB.
           MOVE 3 TO LA. MOVE "AAAAAA" TO IA-REC. WRITE IA-REC.
           MOVE 5 TO LB. MOVE "BBBBBB" TO IB-REC. WRITE IB-REC.
           CLOSE IA IB.
           MERGE SM ASCENDING KEY SM-K USING IA IB GIVING OU.
           OPEN INPUT OU.
           PERFORM 2 TIMES
               READ OU END-READ
               DISPLAY "[" OU-REC(1:LO) "]"
           END-PERFORM.
           CLOSE OU.
           STOP RUN.
