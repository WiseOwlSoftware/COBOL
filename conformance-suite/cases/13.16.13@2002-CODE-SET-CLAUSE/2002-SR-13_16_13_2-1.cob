      *>--- conformance-case
      *> id: 2002-SR-13_16_13_2-1
      *> rules: [2002-SR-13.16.13.2-1]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.13.2 SR1 (CODE-SET clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ALPHA-NAT FOR ALPHANUMERIC IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "CSTEST.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE
           CODE-SET IS ALPHA-NAT.
       01  OUT-REC PIC X(5).
       WORKING-STORAGE SECTION.
       PROCEDURE DIVISION.
           OPEN OUTPUT OUT-FILE
           MOVE "HELLO" TO OUT-REC
           WRITE OUT-REC
           CLOSE OUT-FILE
           MOVE SPACES TO OUT-REC
           OPEN INPUT OUT-FILE
           READ OUT-FILE
               AT END DISPLAY "NO RECORD"
               NOT AT END DISPLAY OUT-REC
           END-READ
           CLOSE OUT-FILE
           STOP RUN.
