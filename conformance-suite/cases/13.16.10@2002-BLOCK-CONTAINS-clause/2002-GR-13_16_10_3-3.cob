      *>--- conformance-case
      *> id: 2002-GR-13_16_10_3-3
      *> rules: [2002-GR-13.16.10.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.10.3 GR3 (BLOCK CONTAINS clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BLKCHR2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "BLKCHR2.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           BLOCK CONTAINS 200 CHARACTERS.
       01  F1-REC.
           05 F1-A PIC X(4).
           05 F1-N PIC N(4).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "ABCD" TO F1-A
           MOVE N"WXYZ" TO F1-N
           WRITE F1-REC
           CLOSE F1
           OPEN INPUT F1
           READ F1
               AT END MOVE "Y" TO WS-EOF
           END-READ
           IF WS-EOF = "N"
               DISPLAY F1-A
               IF F1-N = N"WXYZ"
                   DISPLAY "NAT OK"
               ELSE
                   DISPLAY "NAT BAD"
               END-IF
           END-IF
           CLOSE F1
           STOP RUN.
