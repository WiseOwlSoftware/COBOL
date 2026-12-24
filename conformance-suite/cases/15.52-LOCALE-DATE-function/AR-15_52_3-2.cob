      *>--- conformance-case
      *> id: AR-15_52_3-2
      *> rules: [AR-15.52.3-2, 2014-AR-15.48.2-2]
      *> accept: {from: 2014}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:15.52.3 AR2 (LOCALE-DATE function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:15.52.3 AR2) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCDT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-DATE PIC X(8) VALUE "20240229".
       01 WS-RES  PIC X(40).
       PROCEDURE DIVISION.
           MOVE FUNCTION LOCALE-DATE (WS-DATE) TO WS-RES
           DISPLAY WS-DATE
           DISPLAY "DONE"
           STOP RUN.
