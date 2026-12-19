      *>--- conformance-case
      *> id: SR-14_9_39_3-6
      *> rules: [SR-14.9.39.3-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.39.3 SR6 (SET statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETCOND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-STATUS PIC X VALUE "Q".
          88 IS-YES VALUE "Y".
          88 IS-NO VALUE "N" "X".
       PROCEDURE DIVISION.
           SET IS-YES TO TRUE
           DISPLAY WS-STATUS
           IF IS-YES
              DISPLAY "YES"
           END-IF
           SET IS-NO TO TRUE
           DISPLAY WS-STATUS
           IF IS-NO
              DISPLAY "NO"
           END-IF
           STOP RUN.
