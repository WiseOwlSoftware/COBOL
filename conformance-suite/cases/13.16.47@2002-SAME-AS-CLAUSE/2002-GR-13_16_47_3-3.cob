      *>--- conformance-case
      *> id: 2002-GR-13_16_47_3-3
      *> rules: [2002-GR-13.16.47.3-3]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-3]
      *> source-format: fixed
      *>---
      *> §2002:13.16.47.3 GR3 (SAME AS clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMEUSG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G USAGE BINARY.
          05 T PIC 9(18).
       01 F SAME AS T.
       PROCEDURE DIVISION.
           IF FUNCTION BYTE-LENGTH (F) = FUNCTION BYTE-LENGTH (T)
               DISPLAY "SAME"
           ELSE
               DISPLAY "DIFF"
           END-IF
           STOP RUN.
