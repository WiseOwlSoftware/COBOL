      *>--- conformance-case
      *> id: RV-15_52_4-1
      *> rules: [RV-15.52.4-1, 2014-RV-15.48.3-1]
      *> accept: {from: 2014}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:15.52.4 RV1 (LOCALE-DATE function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:15.52.4 RV1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-ALL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCDATE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-DATE PIC X(80).
       PROCEDURE DIVISION.
           MOVE FUNCTION LOCALE-DATE("20240115") TO WS-DATE
           IF FUNCTION EXCEPTION-STATUS = SPACES
               DISPLAY "NO EXCEPTION"
           ELSE
               DISPLAY "EXCEPTION RAISED"
           END-IF
           IF WS-DATE NOT = SPACES
               DISPLAY "FORMATTED"
           ELSE
               DISPLAY "EMPTY"
           END-IF
           STOP RUN.
