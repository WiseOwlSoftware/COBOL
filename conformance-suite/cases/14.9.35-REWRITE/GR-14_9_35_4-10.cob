      *>--- conformance-case
      *> id: GR-14_9_35_4-10
      *> rules: [GR-14.9.35.4-10, GR-14.9.35.1-p1]
      *> accept: {from: 2023}
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §2023:14.9.35.4 GR10 (REWRITE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWFROM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "RWFROM.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-NEW PIC X(10) VALUE "NEWDATA123".
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           MOVE "OLDDATA000" TO F1-REC
           WRITE F1-REC
           CLOSE F1
           OPEN I-O F1
           READ F1
           REWRITE F1-REC FROM WS-NEW
           DISPLAY WS-NEW
           CLOSE F1
           OPEN INPUT F1
           READ F1
           DISPLAY F1-REC
           CLOSE F1
           STOP RUN.
