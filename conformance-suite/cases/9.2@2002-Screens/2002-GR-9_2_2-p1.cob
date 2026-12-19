      *>--- conformance-case
      *> id: 2002-GR-9_2_2-p1
      *> rules: [2002-GR-9.2.2-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.2.2 p1 (Screens). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test IMPLEMENTOR: A
      *> function key has a function key number ... returned to the run
      *> unit when it is pressed. Only an operator keystroke during an
      *> ACCEPT screen statement sets the CRT status; what the text
      *> leaves to the implementor, which this test does not show: B.3:
      *> 'The CURSOR and CRT STATUS clauses in the SPECIAL-NAMES
      *> paragraph, the screen section, the screen format of the ACCEPT
      *> statement ... are dependent on the functionality of the
      *> processor.' Whether the clause exists, and any key number, are
      *> left open (WiseOwl COBOL's determination: docs/CONFORMANCE.md
      *> row 2002-DOC-B.3-1); by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FKEYNUM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CRT STATUS IS WS-CRT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-CRT          PIC X(4) VALUE "0000".
       01  WS-KEY-NUM      PIC 999 VALUE 5.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "1" TO WS-CRT(1:1)
           MOVE WS-KEY-NUM TO WS-CRT(2:3)
           DISPLAY "CRT STATUS " WS-CRT
           STOP RUN.
