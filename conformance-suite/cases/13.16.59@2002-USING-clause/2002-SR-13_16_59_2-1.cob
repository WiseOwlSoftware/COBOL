      *>--- conformance-case
      *> id: 2002-SR-13_16_59_2-1
      *> rules: [2002-SR-13.16.59.2-1, 2014-SR-13.18.61.2-1,
      *>    SR-13.18.61.3-1]
      *> accept: {from: 2002}
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2002:13.16.59.2 SR1 (USING clause). An output test: the
      *> program must translate and run at 2002 where the implementor
      *> supports the screen facility, the optional module A.4.2, and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USINGCAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TXT     PIC X(6) VALUE "ABC".
       SCREEN SECTION.
       01 SCR.
          05 S-NUM LINE 1 COLUMN 1 PIC 9(3) USING WS-TXT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "TXT=[" WS-TXT "]"
           STOP RUN.
