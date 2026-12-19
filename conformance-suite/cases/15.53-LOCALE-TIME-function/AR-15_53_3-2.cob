      *>--- conformance-case
      *> id: AR-15_53_3-2
      *> rules: [AR-15.53.3-2]
      *> accept: {from: 2023}
      *> requires: [A.4.9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.53.3 AR2 (LOCALE-TIME function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LTIME.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NOW  PIC X(21).
       01 WS-TIME PIC X(6).
       PROCEDURE DIVISION.
           MOVE FUNCTION CURRENT-DATE TO WS-NOW
           MOVE WS-NOW(9:6) TO WS-TIME
           IF FUNCTION LENGTH(FUNCTION LOCALE-TIME(WS-TIME)) > 0
              DISPLAY "CURRENT OK"
           ELSE
              DISPLAY "CURRENT EMPTY"
           END-IF
           IF FUNCTION LENGTH(FUNCTION LOCALE-TIME("235959")) > 0
              DISPLAY "LITERAL OK"
           ELSE
              DISPLAY "LITERAL EMPTY"
           END-IF
           STOP RUN.
