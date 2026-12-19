      *>--- conformance-case
      *> id: SR-13_18_40_3-30
      *> rules: [SR-13.18.40.3-30]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.40.3 SR30 (PICTURE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATPIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAT PICTURE N(3) USAGE NATIONAL.
       01 WS-LEN PICTURE 99.
       01  WS-LEN-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE N"AB" TO WS-NAT
           MOVE FUNCTION LENGTH(WS-NAT) TO WS-LEN
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY WS-LEN-E
           IF WS-NAT = N"AB "
              DISPLAY "PADDED"
           ELSE
              DISPLAY "NOT PADDED"
           END-IF
           STOP RUN.
