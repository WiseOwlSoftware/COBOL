      *>--- conformance-case
      *> id: 2002-GR-9_1_12_7-4
      *> rules: [2002-GR-9.1.12.7-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.12.7 GR4 (I-O status). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> What is the maximum number of record locks one file connector
      *> may hold, and does the 2002 text guarantee a minimum (e.g. at
      *> least one) so a portable program can reach or avoid status 54?
      *> Placed from the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IOST54.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TF ASSIGN TO "IOST54.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  TF.
       01  TF-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT TF
           DISPLAY "OPEN-OUT " WS-ST
           MOVE "RECORD-ONE" TO TF-REC
           WRITE TF-REC
           DISPLAY "WRITE-1 " WS-ST
           MOVE "RECORD-TWO" TO TF-REC
           WRITE TF-REC
           DISPLAY "WRITE-2 " WS-ST
           CLOSE TF
           DISPLAY "CLOSE-1 " WS-ST
           OPEN INPUT TF
           DISPLAY "OPEN-IN " WS-ST
           READ TF
           DISPLAY "READ-1 " WS-ST " " TF-REC
           READ TF
           DISPLAY "READ-2 " WS-ST " " TF-REC
           READ TF
               AT END DISPLAY "READ-3 " WS-ST
           END-READ
           CLOSE TF
           DISPLAY "CLOSE-2 " WS-ST
           STOP RUN.
