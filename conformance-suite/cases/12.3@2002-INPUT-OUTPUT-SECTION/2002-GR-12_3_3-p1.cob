      *>--- conformance-case
      *> id: 2002-GR-12_3_3-p1
      *> rules: [2002-GR-12.3.3-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.3 p1 (Input-output section). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FCWIT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "FCWIT.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "ABC" TO R1
           WRITE R1
           CLOSE F1
           MOVE SPACES TO R1
           OPEN INPUT F1
           READ F1
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY R1
           END-READ
           CLOSE F1
           STOP RUN.
