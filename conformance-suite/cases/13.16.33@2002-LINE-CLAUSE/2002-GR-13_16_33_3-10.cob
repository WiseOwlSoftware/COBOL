      *>--- conformance-case
      *> id: 2002-GR-13_16_33_3-10
      *> rules: [2002-GR-13.16.33.3-10]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.33.3 GR10 (LINE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Does any 2002 text define a DISPLAYed or otherwise
      *> observable result, apart from terminal appearance, by which
      *> LINE/COLUMN positioning of a partly referenced screen record
      *> can be checked? Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LINETEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(5) VALUE "ABCDE".
       SCREEN SECTION.
       01 SCR-REC.
          05 SCR-GRP LINE 3 COLUMN 5.
             10 VALUE "HELLO".
             10 SCR-FLD LINE 5 COLUMN 10 PIC X(5) FROM WS-X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "LINE CLAUSE ACCEPTED".
           DISPLAY WS-X.
           STOP RUN.
