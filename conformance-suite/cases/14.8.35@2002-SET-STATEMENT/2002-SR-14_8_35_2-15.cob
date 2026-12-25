      *>--- conformance-case
      *> id: 2002-SR-14_8_35_2-15
      *> rules: [2002-SR-14.8.35.2-15, 2002-FMT-14.8.35.1]
      *> accept: [2002]
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2002:14.8.35.2 SR15 (SET statement). An output test: the
      *> program must translate and run at 2002 where the implementor
      *> supports the screen facility, the optional module A.4.2, and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * SET ATTRIBUTE NAMING EACH SCREEN-ATTRIBUTE ONLY ONCE
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETATTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(5) VALUE "HELLO".
       SCREEN SECTION.
       01 SCR-1.
          05 SCR-FLD LINE 1 COLUMN 1 PIC X(5) FROM WS-X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET SCR-FLD ATTRIBUTE BLINK ON
                                 HIGHLIGHT OFF
                                 UNDERLINE ON
           DISPLAY "SET DONE"
           STOP RUN.
