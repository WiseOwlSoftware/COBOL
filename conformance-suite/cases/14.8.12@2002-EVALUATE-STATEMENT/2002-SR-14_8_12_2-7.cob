      *>--- conformance-case
      *> id: 2002-SR-14_8_12_2-7
      *> rules: [2002-SR-14.8.12.2-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.12.2 SR7 (EVALUATE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVALSR7.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 7.
       01  B PIC X VALUE "Q".
       PROCEDURE DIVISION.
       MAIN-PARA.
           EVALUATE A ALSO B ALSO TRUE ALSO A
               WHEN 1 ALSO "Q" ALSO TRUE ALSO ANY
                   DISPLAY "W1"
               WHEN > 5 ALSO "Q" ALSO A = 7 ALSO ANY
                   DISPLAY "W2"
               WHEN OTHER
                   DISPLAY "W3"
           END-EVALUATE
           EVALUATE A > 9 ALSO B
               WHEN FALSE ALSO "Q"
                   DISPLAY "F1"
               WHEN OTHER
                   DISPLAY "F2"
           END-EVALUATE
           STOP RUN.
