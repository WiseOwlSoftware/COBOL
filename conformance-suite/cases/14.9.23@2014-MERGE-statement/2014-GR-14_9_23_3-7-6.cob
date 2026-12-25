      *>--- conformance-case
      *> id: 2014-GR-14_9_23_3-7-6
      *> rules: [2014-GR-14.9.23.3-7, GR-14.9.24.4-7,
      *>    2002-GR-14.8.23.3-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.24.4 GR7 b) and §2014:14.9.23.3 GR7 b): "the size of
      *> any record written to file-name-1 is the size of that record
      *> when it was read from file-name-2 or file-name-3, regardless of
      *> the content of the data item referenced by the DEPENDING ON
      *> phrase of either a RECORD IS VARYING clause or an OCCURS clause
      *> specified in the sort-merge file description entry for
      *> file-name-1."
      *> The record of SM has an OCCURS DEPENDING ON W-N, and W-N is 2
      *> during the MERGE, so its own size would be 4. The records read
      *> have 6, 5 and 3 characters and keep them.
      *> Fails if the sizes written are 4, or any other than those read.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G7ODO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
      *> The sequence is named, so no order rests on the native one.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE.
       SPECIAL-NAMES.
           ALPHABET SUITE-SEQUENCE IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IA ASSIGN TO "G7ODOa.dat".
           SELECT IB ASSIGN TO "G7ODOb.dat".
           SELECT OU ASSIGN TO "G7ODOo.dat".
           SELECT SM ASSIGN TO "G7ODOs.tmp".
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
       SD SM RECORD IS VARYING IN SIZE FROM 3 TO 6 CHARACTERS.
       01 SM-REC.
          05 SM-K PIC XX.
          05 SM-T PIC X OCCURS 1 TO 4 DEPENDING ON W-N.
       WORKING-STORAGE SECTION.
       01 LA PIC 9.
       01 LB PIC 9.
       01 LO PIC 9.
       01 LE PIC Z9.
       01 W-N PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT IA.
           MOVE 6 TO LA. MOVE "AA1234" TO IA-REC. WRITE IA-REC.
           MOVE 3 TO LA. MOVE "CC1" TO IA-REC. WRITE IA-REC.
           CLOSE IA.
           OPEN OUTPUT IB.
           MOVE 5 TO LB. MOVE "BB123" TO IB-REC. WRITE IB-REC.
           CLOSE IB.
           MOVE 2 TO W-N.
           MERGE SM ASCENDING KEY SM-K USING IA IB GIVING OU.
           OPEN INPUT OU.
           PERFORM 3 TIMES
               READ OU AT END DISPLAY "EOF" END-READ
               MOVE LO TO LE
               DISPLAY LE " " OU-REC(1:LO)
           END-PERFORM.
           CLOSE OU.
           STOP RUN.
