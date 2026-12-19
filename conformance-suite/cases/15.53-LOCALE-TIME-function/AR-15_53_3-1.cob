      *>--- conformance-case
      *> id: AR-15_53_3-1
      *> rules: [AR-15.53.3-1]
      *> accept: {from: 2023}
      *> requires: [A.4.9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.53.3 AR1 (LOCALE-TIME function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCTIM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TIME PIC X(6) VALUE "123045".
       01 WS-OUT  PIC X(80).
       01 WS-LEN  PIC 9.
       01  WS-LEN-E PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION LOCALE-TIME (WS-TIME) TO WS-OUT
           MOVE FUNCTION LENGTH (WS-TIME) TO WS-LEN
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY WS-LEN-E
           DISPLAY "LOCALE-TIME ACCEPTED"
           STOP RUN.
