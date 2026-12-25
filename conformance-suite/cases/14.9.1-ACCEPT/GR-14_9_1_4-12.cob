      *>--- conformance-case
      *> id: GR-14_9_1_4-12
      *> rules: [GR-14.9.1.4-12, RV-15.46.1-p2, 2014-GR-14.9.1.3-12,
      *>    2014-GR-15.5.1-p1, GR-15.5.2-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.1.4 GR12 (ACCEPT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DOWTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-D1   PIC 9(8).
       01 WS-D2   PIC 9(8).
       01 WS-DOW  PIC 9.
       01 WS-X    PIC X(3).
       01 WS-N    PIC 99.
       01 WS-CALC PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 0 TO WS-D1
           MOVE 1 TO WS-D2
           PERFORM UNTIL WS-D1 = WS-D2
              ACCEPT WS-D1 FROM DATE YYYYMMDD
              ACCEPT WS-DOW FROM DAY-OF-WEEK
              ACCEPT WS-X FROM DAY-OF-WEEK
              ACCEPT WS-N FROM DAY-OF-WEEK
              ACCEPT WS-D2 FROM DATE YYYYMMDD
           END-PERFORM
           COMPUTE WS-CALC = FUNCTION MOD
              (FUNCTION INTEGER-OF-DATE (WS-D1) - 1, 7) + 1
           IF WS-DOW >= 1 AND WS-DOW <= 7
              DISPLAY "RANGE OK"
           ELSE
              DISPLAY "RANGE BAD"
           END-IF
           IF WS-DOW = WS-CALC
              DISPLAY "MONDAY=1 OK"
           ELSE
              DISPLAY "MONDAY=1 BAD"
           END-IF
           IF WS-X(1:1) IS NUMERIC AND WS-X(2:2) = SPACES
              DISPLAY "ONE DIGIT OK"
           ELSE
              DISPLAY "ONE DIGIT BAD"
           END-IF
           IF WS-N(1:1) = "0" AND WS-N = WS-DOW
              DISPLAY "NUMERIC OK"
           ELSE
              DISPLAY "NUMERIC BAD"
           END-IF
           STOP RUN.
