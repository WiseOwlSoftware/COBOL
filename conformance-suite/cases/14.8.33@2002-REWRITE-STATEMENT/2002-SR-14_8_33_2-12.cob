      *>--- conformance-case
      *> id: 2002-SR-14_8_33_2-12
      *> rules: [2002-SR-14.8.33.2-12]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-16, 2002-B.3-19]
      *> source-format: fixed
      *>---
      *> §2002:14.8.33.2 SR12 (REWRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWFILE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "RWTEST.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 WS-REC.
          05 WS-A PIC X(5) VALUE "NEW01".
          05 WS-B PIC X(5) VALUE "ABCDE".
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           MOVE "OLD0000000" TO F1-REC
           WRITE F1-REC
           CLOSE F1
           OPEN I-O F1
           READ F1
           DISPLAY F1-REC
           REWRITE FILE F1 FROM WS-REC
           CLOSE F1
           OPEN INPUT F1
           READ F1
           DISPLAY F1-REC
           CLOSE F1
           STOP RUN.
