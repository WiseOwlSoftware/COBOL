      *>--- conformance-case
      *> id: SR-13_18_24_3-2
      *> rules: [SR-13.18.24.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.24.3 SR2 (FORMAT clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FMTRED.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "FMTRED.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1.
           05  A               PIC X(6).
           05  B REDEFINES A.
               10  B1          PIC X(3).
               10  B2          PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-ALL              PIC X(6).
       01  WS-PARTS REDEFINES WS-ALL.
           05  WS-P1           PIC X(3).
           05  WS-P2           PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "ABCDEF" TO A
           WRITE R1
           MOVE "123" TO WS-P1
           MOVE "456" TO WS-P2
           WRITE R1 FROM WS-ALL
           CLOSE F1
           OPEN INPUT F1
           READ F1
           DISPLAY B2
           DISPLAY B1
           READ F1
           DISPLAY B1
           DISPLAY B2
           CLOSE F1
           STOP RUN.
