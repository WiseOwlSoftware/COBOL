      *>--- conformance-case
      *> id: GR-8_8_4_7_4-2
      *> rules: [GR-8.8.4.7.4-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.4.7.4 GR2 (Simple sign condition). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIGNFLT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F1 USAGE FLOAT-BINARY-64.
       01 F2 USAGE FLOAT-BINARY-64.
       PROCEDURE DIVISION.
           MOVE 0 TO F1
           MOVE -2.5 TO F2
           IF F1 IS ZERO
               DISPLAY "F1 ZERO"
           ELSE
               DISPLAY "F1 NOT ZERO"
           END-IF
           IF F1 IS POSITIVE
               DISPLAY "F1 POSITIVE"
           ELSE
               DISPLAY "F1 NOT POSITIVE"
           END-IF
           IF F1 IS NEGATIVE
               DISPLAY "F1 NEGATIVE"
           ELSE
               DISPLAY "F1 NOT NEGATIVE"
           END-IF
           IF F2 IS NEGATIVE
               DISPLAY "F2 NEGATIVE"
           ELSE
               DISPLAY "F2 NOT NEGATIVE"
           END-IF
           IF F2 IS ZERO
               DISPLAY "F2 ZERO"
           ELSE
               DISPLAY "F2 NOT ZERO"
           END-IF
           IF F2 IS POSITIVE
               DISPLAY "F2 POSITIVE"
           ELSE
               DISPLAY "F2 NOT POSITIVE"
           END-IF
           STOP RUN.
