      *>--- conformance-case
      *> id: AR-15_53_3-3
      *> rules: [AR-15.53.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.53.3 AR3 (LOCALE-TIME function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:15.53.3 AR3) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCTIM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-OUT   PIC X(40).
       01  WS-EXC   PIC X(31).
       PROCEDURE DIVISION.
           MOVE FUNCTION LOCALE-TIME ("235960") TO WS-OUT
           MOVE FUNCTION EXCEPTION-STATUS TO WS-EXC
           IF WS-EXC = "EC-ARGUMENT-FUNCTION"
              DISPLAY "SECONDS 60 REJECTED"
           ELSE
              DISPLAY "SECONDS 60 ACCEPTED"
           END-IF
           MOVE FUNCTION LOCALE-TIME ("240000") TO WS-OUT
           MOVE FUNCTION EXCEPTION-STATUS TO WS-EXC
           IF WS-EXC = "EC-ARGUMENT-FUNCTION"
              DISPLAY "HOUR 24 REJECTED"
           ELSE
              DISPLAY "HOUR 24 ACCEPTED"
           END-IF
           STOP RUN.
