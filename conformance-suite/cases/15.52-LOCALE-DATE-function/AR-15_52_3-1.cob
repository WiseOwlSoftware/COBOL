      *>--- conformance-case
      *> id: AR-15_52_3-1
      *> rules: [AR-15.52.3-1, RV-15.52.1-p2, RV-15.6-T21.46]
      *> accept: {from: 2023}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:15.52.3 AR1 (LOCALE-DATE function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LDATE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-DATE  PIC X(8) VALUE "20230115".
       01 WS-NDATE PIC N(8) VALUE N"20230115".
       01 WS-OUT   PIC X(80).
       01 WS-NOUT  PIC N(80).
       PROCEDURE DIVISION.
           MOVE FUNCTION LOCALE-DATE(WS-DATE) TO WS-OUT
           MOVE FUNCTION LOCALE-DATE(WS-NDATE) TO WS-NOUT
           IF FUNCTION LENGTH(WS-DATE) = 8
               DISPLAY "ALNUM ARG 8"
           END-IF
           IF FUNCTION LENGTH(WS-NDATE) = 8
               DISPLAY "NATIONAL ARG 8"
           END-IF
           DISPLAY "OK"
           STOP RUN.
