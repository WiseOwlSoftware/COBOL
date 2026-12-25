      *>--- conformance-case
      *> id: SR-13_18_13_3-2
      *> rules: [SR-13.18.13.3-2, 2014-SR-13.18.13.2-2, FMT-13.18.13.2,
      *>    2014-FMT-13.18.13.1]
      *> accept: {from: 2014}
      *> requires: [A.3-27]
      *> source-format: fixed
      *>---
      *> §2023:13.18.13.3 SR2 (CODE-SET clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:13.18.13.3 SR2) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSNAT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ALPHA-N FOR NATIONAL IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT CS-FILE ASSIGN TO "CSNATF"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  CS-FILE
           CODE-SET NATIONAL IS ALPHA-N.
       01  CS-REC     PIC N(3) USAGE NATIONAL.
       WORKING-STORAGE SECTION.
       01  WS-NAT     PIC N(3) USAGE NATIONAL.
       PROCEDURE DIVISION.
           OPEN OUTPUT CS-FILE
           MOVE N"ABC" TO CS-REC
           WRITE CS-REC
           CLOSE CS-FILE
           OPEN INPUT CS-FILE
           READ CS-FILE
               AT END DISPLAY "NO RECORD"
           END-READ
           MOVE CS-REC TO WS-NAT
           CLOSE CS-FILE
           IF WS-NAT = N"ABC"
               DISPLAY "NATIONAL OK"
           ELSE
               DISPLAY "NATIONAL BAD"
           END-IF
           STOP RUN.
