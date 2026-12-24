      *>--- conformance-case
      *> id: 2002-GR-13_16_19-p1
      *> rules: [2002-GR-13.16.19-p1]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:13.16.19 p1 (Data division clauses). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ERASETST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG PIC X(8) VALUE "ERASE OK".
       SCREEN SECTION.
       01 SCR-MAIN.
           05 LINE 1 COLUMN 1 VALUE "HEADER" ERASE EOS.
           05 LINE 2 COLUMN 1 VALUE "DETAIL" ERASE EOL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-MSG
           DISPLAY "DONE"
           STOP RUN.
