      *>--- conformance-case
      *> id: 2014-GR-14_9_24_3-3
      *> rules: [2014-GR-14.9.24.3-3]
      *> accept: [2014]
      *> requires: [2014-A.4.4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.24.3 GR3 (MOVE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r18 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R056G3.
      *> 2014:14.9.24.3 GR3: B"" is ZERO for a receiver that is not a
      *> dynamic-length item; a dynamic-length item takes length zero.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC X DYNAMIC LENGTH LIMIT 10.
       01 X PIC X(3) VALUE "???".
       01 E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "PRESET" TO D.
           MOVE B"" TO D X.
           MOVE FUNCTION LENGTH(D) TO E.
           DISPLAY "LEN=[" E "]".
           DISPLAY "X=[" X "]".
           STOP RUN.
