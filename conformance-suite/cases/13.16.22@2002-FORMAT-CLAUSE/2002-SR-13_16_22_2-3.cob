      *>--- conformance-case
      *> id: 2002-SR-13_16_22_2-3
      *> rules: [2002-SR-13.16.22.2-3]
      *> accept: [2002, 2014]
      *> requires: [A.4.8]
      *> source-format: fixed
      *>---
      *> §2002:13.16.22.2 SR3 (FORMAT clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: SR3
      *> forbids only index, object and pointer items under a FORMAT
      *> file. Per 13.3.4.2 SR5 as WiseOwl cites it (not quoted here), a
      *> FORMAT file needs RECORD IS VARYING; this FD has no RECORD
      *> clause; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FMTIDX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "FMTIDX.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1
           RECORD IS VARYING IN SIZE FROM 1 TO 5 CHARACTERS
           FORMAT CHARACTER DATA.
       01 F1-REC.
          05 F1-TXT PIC X(4).
          05 F1-NUM PIC 9.
       WORKING-STORAGE SECTION.
       01 WS-REC.
          05 WS-TXT PIC X(4) VALUE "ABCD".
          05 WS-NUM PIC 9 VALUE 3.
       01 WS-ED PIC Z9.
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           WRITE F1-REC FROM WS-REC
           CLOSE F1
           MOVE WS-NUM TO WS-ED
           DISPLAY WS-TXT
           DISPLAY WS-ED
           STOP RUN.
