      *>--- conformance-case
      *> id: 2002-SR-13_16_61_2-22-legal
      *> rules: [2002-SR-13.16.61.2-22]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR22 (VALUE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR22.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CODE PIC X VALUE "A".
           88 CODE-OK VALUE "A" "B".
           88 CODE-BAD VALUE "Z".
       PROCEDURE DIVISION.
           IF CODE-OK
               DISPLAY "OK"
           ELSE
               DISPLAY "NOT OK"
           END-IF
           SET CODE-BAD TO TRUE
           DISPLAY WS-CODE
           IF CODE-OK
               DISPLAY "OK"
           ELSE
               DISPLAY "NOT OK"
           END-IF
           STOP RUN.
