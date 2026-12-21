      *>--- conformance-case
      *> id: SR-14_9_28_3-15
      *> rules: [SR-14.9.28.3-15]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.28.3 SR15 (PERFORM statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:14.9.28.3 SR15) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PERFEXC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PERFEX1.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F2 ASSIGN TO "PERFEX2.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(5).
       FD  F2.
       01  R2 PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "ABCDE" TO R1
           WRITE R1
           CLOSE F1
           OPEN OUTPUT F2
           CLOSE F2
           OPEN INPUT F1 F2
           PERFORM
               READ F1
               DISPLAY "R1 " R1
               READ F2
               DISPLAY "BODY END"
           WHEN EC-I-O-AT-END FILE F1
               DISPLAY "F1 AT END"
           WHEN EC-I-O-AT-END FILE F2
               DISPLAY "F2 AT END"
           END-PERFORM
           CLOSE F1 F2
           DISPLAY "DONE"
           STOP RUN.
