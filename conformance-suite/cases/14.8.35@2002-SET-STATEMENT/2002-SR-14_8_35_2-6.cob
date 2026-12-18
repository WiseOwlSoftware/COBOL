      *>--- conformance-case
      *> id: 2002-SR-14_8_35_2-6
      *> rules: [2002-SR-14.8.35.2-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.35.2 SR6 (SET statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETCOND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-STATUS PIC X VALUE "N".
          88 STATUS-OK VALUE "Y".
          88 STATUS-BAD VALUE "B" "X".
       PROCEDURE DIVISION.
           DISPLAY WS-STATUS
           SET STATUS-OK TO TRUE
           DISPLAY WS-STATUS
           IF STATUS-OK
               DISPLAY "OK"
           END-IF
           SET STATUS-BAD TO TRUE
           DISPLAY WS-STATUS
           IF STATUS-BAD
               DISPLAY "BAD"
           END-IF
           STOP RUN.
