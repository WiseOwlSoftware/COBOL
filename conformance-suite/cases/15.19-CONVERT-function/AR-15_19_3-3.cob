      *>--- conformance-case
      *> id: AR-15_19_3-3
      *> rules: [AR-15.19.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.19.3 AR3 (CONVERT function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * CONVERT: source-format must differ from destination-format
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CNVFMT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-HEX     PIC X(4) VALUE "4142".
       01  WS-BYTES   PIC X(2).
       01  WS-BACK    PIC X(4).
       PROCEDURE DIVISION.
           MOVE FUNCTION CONVERT (WS-HEX HEX ALPHANUMERIC)
             TO WS-BYTES
           MOVE FUNCTION CONVERT (WS-BYTES ANY ALPHANUMERIC HEX)
             TO WS-BACK
           DISPLAY WS-BACK
           IF WS-BACK = WS-HEX
              DISPLAY "ROUND TRIP OK"
           ELSE
              DISPLAY "ROUND TRIP BAD"
           END-IF
           STOP RUN.
