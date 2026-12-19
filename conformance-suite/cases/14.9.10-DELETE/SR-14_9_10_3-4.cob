      *>--- conformance-case
      *> id: SR-14_9_10_3-4
      *> rules: [SR-14.9.10.3-4]
      *> accept: {from: 2023}
      *> requires: [A.3-31]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.10.3 SR4 (DELETE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:14.9.10.4 GR20) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DELPERF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "DELTEST.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           CLOSE F1
           PERFORM
               DELETE FILE F1
               DISPLAY "IN BODY"
             WHEN EC-I-O
               DISPLAY "I-O EXCEPTION"
           END-PERFORM
           DISPLAY "AFTER"
           STOP RUN.
