      *>--- conformance-case
      *> id: 2002-SR-13_16_31_2-2-legal
      *> rules: [2002-SR-13.16.31.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.31.2 SR2 (Level-number). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LVLTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "LVLTEST.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  REC.
           05  GRP.
               49  A-PART PIC X(3).
                   88  A-IS-ABC VALUE "ABC".
               49  B-PART PIC X(3).
       66  AB-PART RENAMES A-PART THRU B-PART.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "ABC" TO A-PART
           MOVE "DEF" TO B-PART
           WRITE REC
           CLOSE F1
           MOVE SPACES TO REC
           OPEN INPUT F1
           READ F1
               AT END DISPLAY "NO RECORD"
           END-READ
           DISPLAY AB-PART
           IF A-IS-ABC
               DISPLAY "A-IS-ABC TRUE"
           ELSE
               DISPLAY "A-IS-ABC FALSE"
           END-IF
           CLOSE F1
           STOP RUN.
