      *>--- conformance-case
      *> id: FMT-15_52_2
      *> rules: [FMT-15.52.2,
      *>    DOC-A.4.9-3]
      *> accept: {from: 2023}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:15.52.2 (LOCALE-DATE function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LDATE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-D PIC X(8) VALUE "20230115".
       01 WS-R PIC X(80).
       PROCEDURE DIVISION.
           MOVE SPACES TO WS-R
           MOVE FUNCTION LOCALE-DATE (WS-D) TO WS-R
           IF WS-R NOT = SPACES
              DISPLAY "FORMATTED"
           ELSE
              DISPLAY "EMPTY"
           END-IF
           DISPLAY "DONE"
           STOP RUN.
