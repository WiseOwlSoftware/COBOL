      *>--- conformance-case
      *> id: SR-14_9_27_3-9
      *> rules: [SR-14.9.27.3-9]
      *> accept: {from: 2023}
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.27.3 SR9 (OPEN statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPENIO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "TFILEIO"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 WS-ST PIC XX.
       PROCEDURE DIVISION.
           OPEN OUTPUT F
           MOVE "ORIGINAL" TO F-REC
           WRITE F-REC
           CLOSE F
           OPEN I-O F
           DISPLAY WS-ST
           READ F
           MOVE "UPDATED" TO F-REC
           REWRITE F-REC
           DISPLAY WS-ST
           CLOSE F
           OPEN INPUT F
           READ F
           DISPLAY F-REC(1:7)
           CLOSE F
           STOP RUN.
