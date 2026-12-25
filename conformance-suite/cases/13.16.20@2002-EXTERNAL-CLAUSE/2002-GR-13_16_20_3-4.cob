      *>--- conformance-case
      *> id: 2002-GR-13_16_20_3-4
      *> rules: [2002-GR-13.16.20.3-4, 2014-GR-13.18.22.3-1,
      *>    2014-GR-13.18.22.3-3, 2014-FMT-13.18.22.1,
      *>    2002-GR-13.16.20.3-3, 2002-FMT-13.16.20.1,
      *>    2002-GR-13.16.20.3-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:13.16.20.3 GR4 (EXTERNAL clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SHARED-REC EXTERNAL.
           05  F1 PIC X(3).
           05  F2 PIC X(3).
       PROCEDURE DIVISION.
           MOVE "ABC" TO F1
           MOVE "XYZ" TO F2
           CALL "SUBP"
           DISPLAY SHARED-REC
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SHARED-REC EXTERNAL PIC X(6).
       01  ALT-REC REDEFINES SHARED-REC.
           05  A1 PIC X(2).
           05  A2 PIC X(4).
       PROCEDURE DIVISION.
           DISPLAY A1
           DISPLAY A2
           MOVE "QQ" TO A1
           GOBACK.
       END PROGRAM SUBP.
