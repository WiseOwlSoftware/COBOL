      *>--- conformance-case
      *> id: 2002-GR-9_2_1-p1
      *> rules: [2002-GR-9.2.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.2.1 p1 (Screens). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test IMPLEMENTOR: A screen
      *> is a grid of rows and columns where a column is one
      *> alphanumeric character position; the program DISPLAYs unedited
      *> numeric items, breaking portability; what the text leaves to
      *> the implementor, which this test does not show: B.3 item 1: the
      *> screen section and screen DISPLAY/ACCEPT 'are dependent on the
      *> functionality of the processor'. 9.2.1: the national column
      *> correspondence is 'specified by the implementor'. So no
      *> portable output shows screen columns (WiseOwl COBOL's
      *> determination: docs/CONFORMANCE.md row 2002-DOC-B.3-1); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCRCOL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TEXT   PIC X(10) VALUE "HELLO".
       01 WS-START  PIC 99 VALUE 5.
       01 WS-END    PIC 99 VALUE 0.
       01 WS-LEN    PIC 99 VALUE 0.
       01 ED-START  PIC Z9.
       01 ED-END    PIC Z9.
       01 ED-LEN    PIC Z9.
       PROCEDURE DIVISION.
           MOVE FUNCTION LENGTH(WS-TEXT) TO WS-LEN
           COMPUTE WS-END = WS-START + WS-LEN - 1
           MOVE WS-LEN TO ED-LEN
           MOVE WS-START TO ED-START
           MOVE WS-END TO ED-END
           DISPLAY "LEN " ED-LEN
           DISPLAY "COLS " ED-START "-" ED-END
           STOP RUN.
