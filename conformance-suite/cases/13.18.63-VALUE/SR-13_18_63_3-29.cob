      *>--- conformance-case
      *> id: SR-13_18_63_3-29
      *> rules: [SR-13.18.63.3-29]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.63.3 SR29 (VALUE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FLAG PIC 1 VALUE B"1".
          88 FLAG-ON VALUE B"1".
          88 FLAG-OFF VALUE B"0".
       PROCEDURE DIVISION.
           IF FLAG-ON
               DISPLAY "ON"
           ELSE
               DISPLAY "NOT ON"
           END-IF
           SET FLAG-OFF TO TRUE
           IF FLAG-OFF
               DISPLAY "OFF"
           ELSE
               DISPLAY "NOT OFF"
           END-IF
           IF FLAG-ON
               DISPLAY "ON"
           ELSE
               DISPLAY "NOT ON"
           END-IF
           STOP RUN.
