      *>--- conformance-case
      *> id: 1985-GR-VII_4_5_4-5
      *> rules: [1985-GR-VII.4.5.4-5]
      *> accept: [85]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §1985:VII.4.5.4 GR5 (THE REWRITE STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO DISKFILE.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           LABEL RECORDS ARE STANDARD.
       01  F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-REC PIC X(10) VALUE "NEWVALUE01".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1.
           MOVE "OLDVALUE01" TO F1-REC.
           WRITE F1-REC.
           CLOSE F1.
           OPEN I-O F1.
           READ F1 AT END DISPLAY "EOF".
           REWRITE F1-REC FROM WS-REC.
           DISPLAY WS-REC.
           CLOSE F1.
           STOP RUN.
