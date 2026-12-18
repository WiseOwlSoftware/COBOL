      *>--- conformance-case
      *> id: 2002-GR-13_16_6_2-1
      *> rules: [2002-GR-13.16.6.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.6.2 GR1 (BELL clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> How can a program make the audio tone observable, so that
      *> sounding once per DISPLAY screen statement, rather than once
      *> per BELL entry or not at all, shows in its output? Placed from
      *> the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BELLTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-COUNT        PIC 9 VALUE 2.
       01  WS-MSG          PIC X(5) VALUE "HELLO".
       SCREEN SECTION.
       01  BELL-SCREEN.
           05  LINE 1 COLUMN 1 VALUE "FIRST" BELL.
           05  LINE 2 COLUMN 1 VALUE "SECOND" BELL.
           05  LINE 3 COLUMN 1 PIC X(5) FROM WS-MSG.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "BELL CLAUSE ACCEPTED"
           DISPLAY "ENTRIES WITH BELL: " WS-COUNT
           STOP RUN.
