      *>--- conformance-case
      *> id: 2002-GR-14_8_33_3-9
      *> rules: [2002-GR-14.8.33.3-9, 2014-GR-14.9.33.3-3,
      *>    2014-GR-14.9.33.3-9]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-16, 2002-B.3-19, 2014-A.3-26, 2014-A.3-29]
      *> source-format: fixed
      *>---
      *> §2002:14.8.33.3 GR9 (REWRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWFROM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "RWFROM.DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 WS-STAT PIC XX.
       01 WS-NEW PIC X(10) VALUE "NEWDATA123".
       PROCEDURE DIVISION.
       MAIN-PARA.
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
