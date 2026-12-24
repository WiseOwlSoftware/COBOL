      *>--- conformance-case
      *> id: 2002-GR-13_16_14_3-11
      *> rules: [2002-GR-13.16.14.3-11]
      *> accept: [2002, 2014]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.14.3 GR11 (COLUMN clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR11: an entry with a LINE clause and no
      *> subordinate printable item gives a blank report line; the test
      *> reads that back through the physical form of report output;
      *> what the text leaves to the implementor, which this test does
      *> not show: Report lines are written with vertical positioning,
      *> as WRITE ADVANCING does. How the spacing and trailing spaces
      *> look when the file is read back as 10-character records is left
      *> to the processor (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.3-21); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> No RECORD clause: the report writer logical record structure
      *> is the implementor's (§2002:13.3.4.3 GR4), so an explicit size
      *> may not hold it; a report file needs no RECORD clause
      *> (§2002:13.16.41.2 SR1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWBLANK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RWBLANK.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-LC PIC Z(4)9.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 20 LINES.
       01  DET TYPE DETAIL.
           05 LINE 2.
              10 COLUMN 1 PIC X(3) VALUE "AAA".
           05 LINE PLUS 1.
           05 LINE PLUS 1.
              10 COLUMN 1 PIC X(3) VALUE "BBB".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DET
           MOVE LINE-COUNTER TO WS-LC
           DISPLAY "LC=" WS-LC
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
