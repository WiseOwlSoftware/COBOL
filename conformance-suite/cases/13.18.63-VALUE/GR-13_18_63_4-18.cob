      *>--- conformance-case
      *> id: GR-13_18_63_4-18
      *> rules: [GR-13.18.63.4-18]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.63.4 GR18 (VALUE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:14.7.8 GR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALTHRU2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-NUM PIC 99 VALUE 0.
           88  IN-RANGE VALUE 10 THROUGH 20.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 10 TO WS-NUM
           IF IN-RANGE DISPLAY "10 IN" ELSE DISPLAY "10 OUT" END-IF
           MOVE 20 TO WS-NUM
           IF IN-RANGE DISPLAY "20 IN" ELSE DISPLAY "20 OUT" END-IF
           MOVE 21 TO WS-NUM
           IF IN-RANGE DISPLAY "21 IN" ELSE DISPLAY "21 OUT" END-IF
           STOP RUN.
