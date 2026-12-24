      *>--- conformance-case
      *> id: 2002-FMT-7_2_11_1
      *> rules: [2002-FMT-7.2.11.1,
      *>    2014-FMT-7.3.12.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:7.2.11.1 (FLAG-85 directive). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       >>FLAG-85 ALL ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLAGTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9(2) VALUE 12.
       01 WS-B PIC 9(2).
       01  WS-B-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE WS-A TO WS-B
           MOVE WS-B TO WS-B-E
           DISPLAY "FLAG OK " WS-B-E
           STOP RUN.
