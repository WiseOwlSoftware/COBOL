      *>--- conformance-case
      *> id: SR-12_4_5_8_3-3
      *> rules: [SR-12.4.5.8.3-3, 2014-SR-12.4.4.7.2-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The rule is §2014:12.4.4.7.2 SR3 at 2014.
      *> §2023:12.4.5.8.3 SR3 (FILE STATUS clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FSTAT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "FSTAT.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 WS-FS.
          05 WS-FS1 PIC X.
          05 WS-FS2 PIC X.
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           DISPLAY WS-FS
           MOVE "ABCD" TO F1-REC
           WRITE F1-REC
           DISPLAY WS-FS
           CLOSE F1
           DISPLAY WS-FS
           OPEN INPUT F1
           READ F1
           DISPLAY WS-FS " " F1-REC
           READ F1
           DISPLAY WS-FS " " WS-FS1
           CLOSE F1
           STOP RUN.
