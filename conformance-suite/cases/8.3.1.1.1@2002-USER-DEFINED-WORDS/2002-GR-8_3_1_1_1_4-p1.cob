      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_1_4-p1
      *> rules: [2002-GR-8.3.1.1.1.4-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.1.4 p1 (User-defined words). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS ABC-CLASS IS "A" "B" "C".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W1 PIC X(4) VALUE "CABA".
       01 W2 PIC X(4) VALUE "CABD".
       01 W3 PIC X(4) VALUE "CAB ".
       PROCEDURE DIVISION.
           IF W1 IS ABC-CLASS
               DISPLAY "W1 YES"
           ELSE
               DISPLAY "W1 NO"
           END-IF
           IF W2 IS ABC-CLASS
               DISPLAY "W2 YES"
           ELSE
               DISPLAY "W2 NO"
           END-IF
           IF W3 IS NOT ABC-CLASS
               DISPLAY "W3 NOT"
           ELSE
               DISPLAY "W3 IS"
           END-IF
           STOP RUN.
