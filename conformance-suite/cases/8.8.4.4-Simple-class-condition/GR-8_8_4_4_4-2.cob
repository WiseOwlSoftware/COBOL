      *>--- conformance-case
      *> id: GR-8_8_4_4_4-2
      *> rules: [GR-8.8.4.4.4-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.4.4.4 GR2 (Simple class condition). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSNOT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM PIC X(3) VALUE "123".
       01 WS-ALP PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
           IF WS-NUM IS NOT NUMERIC
               DISPLAY "NUM NOT NUMERIC"
           ELSE
               DISPLAY "NUM NUMERIC"
           END-IF
           IF WS-ALP IS NOT NUMERIC
               DISPLAY "ALP NOT NUMERIC"
           ELSE
               DISPLAY "ALP NUMERIC"
           END-IF
           IF WS-ALP IS NOT ALPHABETIC
               DISPLAY "ALP NOT ALPHABETIC"
           ELSE
               DISPLAY "ALP ALPHABETIC"
           END-IF
           IF WS-NUM IS NOT ALPHABETIC
               DISPLAY "NUM NOT ALPHABETIC"
           ELSE
               DISPLAY "NUM ALPHABETIC"
           END-IF
           STOP RUN.
