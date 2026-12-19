      *>--- conformance-case
      *> id: 2002-GR-13_16_44_3-1
      *> rules: [2002-GR-13.16.44.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.44.3 GR1 (REPORT clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Lines 28 and 30 DISPLAY WS-N, an unedited numeric PIC 9 item,
      *> which the portability rule forbids. Fix: make WS-N
      *> numeric-edited PIC Z; LINE-COUNTER values 1 and 2 still show;
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPTTWO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO "PRTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE
           REPORTS ARE RPT-A RPT-B.
       WORKING-STORAGE SECTION.
       01  WS-N PIC Z.
       REPORT SECTION.
       RD  RPT-A.
       01  DET-A TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "AAAAA".
       RD  RPT-B.
       01  DET-B TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "BBBBB".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT-FILE.
           INITIATE RPT-A RPT-B.
           GENERATE DET-A.
           GENERATE DET-B.
           GENERATE DET-B.
           MOVE LINE-COUNTER OF RPT-A TO WS-N.
           DISPLAY "A " WS-N.
           MOVE LINE-COUNTER OF RPT-B TO WS-N.
           DISPLAY "B " WS-N.
           TERMINATE RPT-A RPT-B.
           CLOSE PRT-FILE.
           DISPLAY "DONE".
           STOP RUN.
