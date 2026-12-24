      *>--- conformance-case
      *> id: 2002-GR-14_8_33_3-13
      *> rules: [2002-GR-14.8.33.3-13, 2014-GR-14.9.33.3-13]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-16, 2002-B.3-19, 2014-A.3-26, 2014-A.3-29]
      *> source-format: fixed
      *>---
      *> §2002:14.8.33.3 GR13 (REWRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "RWTESTF"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 WS-STAT PIC XX VALUE "99".
       PROCEDURE DIVISION.
           OPEN OUTPUT F
           MOVE "AAAAAAAAAA" TO F-REC
           WRITE F-REC
           CLOSE F
           OPEN I-O F
           READ F
           MOVE "99" TO WS-STAT
           MOVE "BBBBBBBBBB" TO F-REC
           REWRITE F-REC
           DISPLAY WS-STAT
           CLOSE F
           STOP RUN.
