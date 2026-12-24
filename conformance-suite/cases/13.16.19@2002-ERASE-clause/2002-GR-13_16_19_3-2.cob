      *>--- conformance-case
      *> id: 2002-GR-13_16_19_3-2
      *> rules: [2002-GR-13.16.19.3-2]
      *> accept: [2002]
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2002:13.16.19.3 GR2 (ERASE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Since erasure during an ACCEPT screen shows only on
      *> the terminal and ACCEPT input is operator-supplied, does the
      *> 2002 text define any DISPLAYed output that would differ if
      *> ERASE were not ignored? Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ERASETST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(10) VALUE "ERASE-SKIP".
       01 WS-FLAG PIC 9 VALUE 0.
       01 RESULT-GAP PIC X(60) VALUE ALL "*".
       SCREEN SECTION.
       01 SCR-IN.
          05 LINE 1 COLUMN 1 ERASE EOL PIC X(10) USING WS-NAME.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-FLAG = 1
              ACCEPT SCR-IN
           END-IF
           DISPLAY RESULT-GAP
           DISPLAY WS-NAME
           DISPLAY RESULT-GAP
           DISPLAY "ERASE CLAUSE ACCEPTED"
           STOP RUN.
