      *>--- conformance-case
      *> id: 2002-GR-13_16_12_3-2
      *> rules: [2002-GR-13.16.12.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.12.3 GR2 (CODE clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test IMPLEMENTOR:
      *> GR2: the characters occupied by literal-1 ... are not included
      *> in the descriptions of the lines in the report, but are
      *> included in the logical record size; what the text leaves to
      *> the implementor, which this test does not show: B.3 item 21:
      *> the ADVANCING phrase 'is dependent upon a device capable of
      *> vertical positioning'. Report lines are written with implied
      *> vertical positioning, so how they sit in the file and read back
      *> through IFILE is left open (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.3-21); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CODETEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "CODERPT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE
           RECORD CONTAINS 12 CHARACTERS
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT
           CODE "AB".
       01  DL TYPE IS DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "HELLO".
           05 COLUMN 6 PIC X(5) VALUE "WORLD".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RFILE
           INITIATE RPT
           GENERATE DL
           TERMINATE RPT
           CLOSE RFILE
           DISPLAY "REPORT WITH CODE WRITTEN"
           STOP RUN.
