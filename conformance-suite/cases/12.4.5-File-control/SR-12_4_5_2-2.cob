      *>--- conformance-case
      *> id: SR-12_4_5_2-2
      *> rules: [SR-12.4.5.2-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.4.5.2 SR2 (File control entry). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:12.4.5.2 SR2) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SELOUT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "SELOUT1.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(5).
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           MOVE "ALPHA" TO R1
           WRITE R1
           CLOSE F1
           CALL "SELIN"
           OPEN INPUT F1
           READ F1
           DISPLAY R1
           CLOSE F1
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SELIN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "SELOUT2.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(5).
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           MOVE "BRAVO" TO R1
           WRITE R1
           CLOSE F1
           OPEN INPUT F1
           READ F1
           DISPLAY R1
           CLOSE F1
           GOBACK.
       END PROGRAM SELIN.
       END PROGRAM SELOUT.
