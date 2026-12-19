      *>--- conformance-case
      *> id: SR-14_9_35_3-11
      *> rules: [SR-14.9.35.3-11]
      *> accept: {from: 2023}
      *> requires: [A.3-32, A.3-35, A.4.13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.35.3 SR11 (REWRITE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REWFILE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-FILE ASSIGN TO "REWFILE.DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-FILE.
       01  SEQ-REC              PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-NEW               PIC X(10) VALUE "ZZZZ".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SEQ-FILE
           MOVE "AAAA" TO SEQ-REC
           WRITE SEQ-REC
           MOVE "BBBB" TO SEQ-REC
           WRITE SEQ-REC
           CLOSE SEQ-FILE
           OPEN I-O SEQ-FILE
           READ SEQ-FILE
           REWRITE FILE SEQ-FILE FROM WS-NEW
           CLOSE SEQ-FILE
           OPEN INPUT SEQ-FILE
           READ SEQ-FILE
           DISPLAY "REC1=" SEQ-REC(1:4)
           READ SEQ-FILE
           DISPLAY "REC2=" SEQ-REC(1:4)
           CLOSE SEQ-FILE
           STOP RUN.
