      *>--- conformance-case
      *> id: 2002-GR-13_16_41_3-6
      *> rules: [2002-GR-13.16.41.3-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.41.3 GR6 (RECORD clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECFIX2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "RECFIX2.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           RECORD CONTAINS 20 CHARACTERS.
       01  F1-REC PIC X(20).
       01  F1-ALT.
           05 F1-A PIC X(10).
           05 F1-B PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-EOF   PIC X VALUE "N".
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           MOVE "AAAAAAAAAABBBBBBBBBB" TO F1-REC
           WRITE F1-REC
           MOVE "CCCCCCCCCC" TO F1-A
           MOVE "DDDDDDDDDD" TO F1-B
           WRITE F1-ALT
           CLOSE F1
           OPEN INPUT F1
           PERFORM UNTIL WS-EOF = "Y"
               READ F1
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       DISPLAY "[" F1-A "|" F1-B "]"
               END-READ
           END-PERFORM
           CLOSE F1
           STOP RUN.
