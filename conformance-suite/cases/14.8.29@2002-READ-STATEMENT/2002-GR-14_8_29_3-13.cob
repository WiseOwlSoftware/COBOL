      *>--- conformance-case
      *> id: 2002-GR-14_8_29_3-13
      *> rules: [2002-GR-14.8.29.3-13, 2014-GR-14.9.29.3-14]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.29.3 GR13 (READ statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDTRUNC.
      *> §2002:14.8.29.3 GR13: a record longer than the maximum size of
      *> the reading description is truncated on the right to that size,
      *> the READ is successful and the I-O status shows a record length
      *> conflict ('04', §2002:9.1.12). The 5-byte record read through a
      *> 10-byte minimum: successful, '04', first 5 bytes delivered.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT WRF ASSIGN TO "rdtrunc.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS WS.
           SELECT RDF ASSIGN TO "rdtrunc.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS RS.
       DATA DIVISION.
       FILE SECTION.
       FD  WRF RECORD IS VARYING IN SIZE FROM 5 TO 30 CHARACTERS
               DEPENDING ON WL.
       01  W30 PIC X(30).
       FD  RDF RECORD IS VARYING IN SIZE FROM 10 TO 20 CHARACTERS
               DEPENDING ON RL.
       01  R20 PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS PIC XX.
       01  RS PIC XX.
       01  WL PIC 99.
       01  RL PIC 99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT WRF
           MOVE "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123" TO W30
           MOVE 30 TO WL
           WRITE W30
           MOVE "VWXYZ" TO W30
           MOVE 5 TO WL
           WRITE W30
           CLOSE WRF
           OPEN INPUT RDF
           DISPLAY "OPEN " RS
           MOVE ALL "*" TO R20
           READ RDF
               AT END DISPLAY "AE-WRONG"
               NOT AT END DISPLAY "NAE1 " RS " [" R20 "]"
           END-READ
           MOVE ALL "*" TO R20
           READ RDF
               AT END DISPLAY "AE-WRONG"
               NOT AT END DISPLAY "NAE2 " RS " [" R20(1:5) "]"
           END-READ
           READ RDF
               AT END DISPLAY "AE " RS
           END-READ
           CLOSE RDF
           STOP RUN.
