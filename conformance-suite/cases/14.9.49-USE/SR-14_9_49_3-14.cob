      *>--- conformance-case
      *> id: SR-14_9_49_3-14
      *> rules: [SR-14.9.49.3-14]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.49.3 SR14 (USE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:14.9.49.3 SR14) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USEPAIR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "USEPF1.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS1.
           SELECT F2 ASSIGN TO "USEPF2.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(5).
       FD  F2.
       01  R2 PIC X(5).
       WORKING-STORAGE SECTION.
       01  FS1 PIC XX.
       01  FS2 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-AT-END FILE F1.
       D1P.
           DISPLAY "D1 " FS1.
       D2 SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-AT-END FILE F2.
       D2P.
           DISPLAY "D2 " FS2.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT F1
           MOVE "ABCDE" TO R1
           WRITE R1
           CLOSE F1
           OPEN INPUT F1
           READ F1
           DISPLAY "R1 " R1
           READ F1
           CLOSE F1
           OPEN OUTPUT F2
           CLOSE F2
           OPEN INPUT F2
           READ F2
           CLOSE F2
           DISPLAY "DONE"
           STOP RUN.
