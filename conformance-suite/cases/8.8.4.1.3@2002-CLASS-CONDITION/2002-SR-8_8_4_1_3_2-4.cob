      *>--- conformance-case
      *> id: 2002-SR-8_8_4_1_3_2-4
      *> rules: [2002-SR-8.8.4.1.3.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.1.3.2 SR4 (Class condition). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(4) VALUE "1010".
       01 WS-B PIC X(4) VALUE "10A1".
       PROCEDURE DIVISION.
           IF WS-A IS BOOLEAN
               DISPLAY "A BOOLEAN"
           ELSE
               DISPLAY "A NOT BOOLEAN"
           END-IF
           IF WS-B IS BOOLEAN
               DISPLAY "B BOOLEAN"
           ELSE
               DISPLAY "B NOT BOOLEAN"
           END-IF
           IF WS-B IS NOT BOOLEAN
               DISPLAY "B NOT BOOLEAN TRUE"
           END-IF
           STOP RUN.
