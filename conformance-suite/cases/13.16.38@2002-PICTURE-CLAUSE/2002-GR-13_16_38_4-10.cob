      *>--- conformance-case
      *> id: 2002-GR-13_16_38_4-10
      *> rules: [2002-GR-13.16.38.4-10, 2014-GR-13.18.40.4-10,
      *>    2014-FMT-13.18.40.1, 2002-FMT-13.16.38.1,
      *>    GR-13.18.40.5-10]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:13.16.38.4 GR10 (PICTURE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> E has the same picture without BLANK WHEN ZERO. The clause
      *> takes precedence for the value zero alone: 1234.5 is locale
      *> edited in W as in E, and zero is blank in W and edited in E.
      *> Fails if the clause blanks the item for every value or turns
      *> the locale editing off.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BWZLOC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC Z(5)9.99 LOCALE SIZE IS 12 BLANK WHEN ZERO.
       01  E PIC Z(5)9.99 LOCALE SIZE IS 12.
       PROCEDURE DIVISION.
           MOVE ZERO TO W
           IF W = SPACES
               DISPLAY "BLANK"
           ELSE
               DISPLAY "NOT BLANK"
           END-IF
           MOVE ZERO TO E
           IF E = SPACES
               DISPLAY "E BLANK"
           ELSE
               DISPLAY "E NOT BLANK"
           END-IF
           MOVE 1234.5 TO W E
           IF W = E AND W NOT = SPACES
               DISPLAY "EDITED"
           ELSE
               DISPLAY "NOT EDITED"
           END-IF
           STOP RUN.
