      *>--- conformance-case
      *> id: SR-13_18_63_3-37
      *> rules: [SR-13.18.63.3-37, 2014-FMT-13.16.1]
      *> accept: {from: 2014}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR37 (VALUE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:13.18.63.3 SR37) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALIDP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CODE PIC X VALUE "A".
          88 CODE-OK VALUES "A" "B" ARE VALID.
       01 WS-FLAG PIC X VALUE "N".
          88 FLAG-BAD VALUE "X" IS INVALID.
       PROCEDURE DIVISION.
           IF CODE-OK
              DISPLAY "CODE OK"
           ELSE
              DISPLAY "CODE NOT OK"
           END-IF
           IF FLAG-BAD
              DISPLAY "FLAG BAD"
           ELSE
              DISPLAY "FLAG NOT BAD"
           END-IF
           STOP RUN.
