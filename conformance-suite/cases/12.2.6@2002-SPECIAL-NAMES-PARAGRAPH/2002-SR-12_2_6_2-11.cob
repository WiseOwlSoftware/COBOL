      *>--- conformance-case
      *> id: 2002-SR-12_2_6_2-11
      *> rules: [2002-SR-12.2.6.2-11]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.6.2 SR11 (SPECIAL-NAMES paragraph). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR11.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS HEX-DIGIT IS "0" THRU "9" "A" THRU "F".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W1 PIC X(4) VALUE "1A2F".
       01 W2 PIC X(4) VALUE "1G2F".
       PROCEDURE DIVISION.
           IF W1 IS HEX-DIGIT
               DISPLAY "W1 HEX"
           ELSE
               DISPLAY "W1 NOT HEX"
           END-IF
           IF W2 IS HEX-DIGIT
               DISPLAY "W2 HEX"
           ELSE
               DISPLAY "W2 NOT HEX"
           END-IF
           STOP RUN.
