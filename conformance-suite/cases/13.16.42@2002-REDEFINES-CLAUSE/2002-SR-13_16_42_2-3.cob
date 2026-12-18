      *>--- conformance-case
      *> id: 2002-SR-13_16_42_2-3
      *> rules: [2002-SR-13.16.42.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.42.2 SR3 (REDEFINES clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDFFS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "RDFOUT.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE.
       01  OUT-REC.
           05  R-A             PIC X(4).
           05  R-B REDEFINES R-A.
               10  R-B1        PIC X(2).
               10  R-B2        PIC X(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT OUT-FILE
           MOVE "ABCD" TO R-A
           DISPLAY R-B1
           DISPLAY R-B2
           MOVE "WXYZ" TO R-B
           DISPLAY R-A
           WRITE OUT-REC
           CLOSE OUT-FILE
           STOP RUN.
