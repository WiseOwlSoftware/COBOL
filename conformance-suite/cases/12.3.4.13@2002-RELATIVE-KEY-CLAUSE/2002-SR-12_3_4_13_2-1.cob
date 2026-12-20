      *>--- conformance-case
      *> id: 2002-SR-12_3_4_13_2-1
      *> rules: [2002-SR-12.3.4.13.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.4.13.2 SR1 (RELATIVE KEY clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELQUAL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO "RELQUAL.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS REL-KEY OF KEY-GROUP-A.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE.
       01  REL-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  KEY-GROUP-A.
           05 REL-KEY PIC 9(4).
       01  KEY-GROUP-B.
           05 REL-KEY PIC 9(4).
       01  REL-KEY-E1 PIC ZZZ9.
       PROCEDURE DIVISION.
           OPEN OUTPUT REL-FILE
           MOVE 3 TO REL-KEY OF KEY-GROUP-A
           MOVE 9 TO REL-KEY OF KEY-GROUP-B
           MOVE "HELLO" TO REL-REC
           WRITE REL-REC
           CLOSE REL-FILE
           OPEN INPUT REL-FILE
           MOVE 3 TO REL-KEY OF KEY-GROUP-A
           MOVE SPACES TO REL-REC
           READ REL-FILE
           DISPLAY REL-REC
           MOVE REL-KEY OF KEY-GROUP-A TO REL-KEY-E1
           DISPLAY "KEY " REL-KEY-E1
           CLOSE REL-FILE
           STOP RUN.
