      *>--- conformance-case
      *> id: SR-8_8_4_7_3-2
      *> rules: [SR-8.8.4.7.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.4.7.3 SR2 (Simple sign condition). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:8.8.4.7.3 SR2) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SGNFLT2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  F1  USAGE FLOAT-BINARY-64.
       01  F2  USAGE FLOAT-BINARY-32.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE -2.5 TO F1
           IF F1 IS NEGATIVE
               DISPLAY "F1 NEG"
           ELSE
               DISPLAY "F1 NOT NEG"
           END-IF
           MOVE 4 TO F2
           IF F2 IS NOT ZERO
               DISPLAY "F2 NOT ZERO"
           ELSE
               DISPLAY "F2 ZERO"
           END-IF
           STOP RUN.
