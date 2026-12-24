      *>--- conformance-case
      *> id: 2002-SR-14_8_33_2-1-legal
      *> rules: [2002-SR-14.8.33.2-1]
      *> accept: [2002]
      *> requires: [2002-B.3-16, 2002-B.3-19]
      *> source-format: fixed
      *>---
      *> §2002:14.8.33.2 SR1 (REWRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWFROM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "RWFROM.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 W-REC PIC X(5) VALUE "NEW01".
       PROCEDURE DIVISION.
           OPEN OUTPUT F
           MOVE "OLD01" TO F-REC
           WRITE F-REC
           CLOSE F
           OPEN I-O F
           READ F
           REWRITE F-REC FROM W-REC
           CLOSE F
           OPEN INPUT F
           READ F
           DISPLAY F-REC
           CLOSE F
           DISPLAY W-REC
           STOP RUN.
