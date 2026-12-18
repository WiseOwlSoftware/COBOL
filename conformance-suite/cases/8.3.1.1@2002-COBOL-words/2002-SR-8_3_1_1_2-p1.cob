      *>--- conformance-case
      *> id: 2002-SR-8_3_1_1_2-p1
      *> rules: [2002-SR-8.3.1.1.2-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.2 p1 (COBOL words). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> Must a conforming compiler accept GENERIC-COMPUTER as a
      *> computer-name in SOURCE-COMPUTER/OBJECT-COMPUTER, or may its
      *> own system-name formation rules reject it? Placed from the
      *> audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SYSNAME1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. GENERIC-COMPUTER.
       OBJECT-COMPUTER. GENERIC-COMPUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-COUNT PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 1 TO WS-COUNT
           DISPLAY "COMPUTER-NAME ACCEPTED"
           DISPLAY WS-COUNT
           STOP RUN.
