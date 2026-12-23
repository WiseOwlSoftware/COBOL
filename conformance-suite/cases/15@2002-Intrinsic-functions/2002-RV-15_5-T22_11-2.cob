      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_11-2
      *> rules: [2002-RV-15.5-T22.11, 2014-RV-15.6-T22.12,
      *>    2014-AR-15.3-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 11 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:15.16.2 RV1: 21 characters; positions 1-8 the calendar
      *> date, 9-16 time, 17 sign, 18-21 differential.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CURDTF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-D1 PIC 9(8).
       01 WS-D2 PIC 9(8).
       01 WS-CD PIC X(21).
       01 WS-L  PIC 99.
       PROCEDURE DIVISION.
           ACCEPT WS-D1 FROM DATE YYYYMMDD
           MOVE FUNCTION CURRENT-DATE TO WS-CD
           ACCEPT WS-D2 FROM DATE YYYYMMDD
           COMPUTE WS-L = FUNCTION LENGTH(FUNCTION CURRENT-DATE)
           DISPLAY WS-L
           IF WS-CD (1:8) NUMERIC AND WS-CD (1:8) >= WS-D1
              AND WS-CD (1:8) <= WS-D2
               DISPLAY "DATE OK"
           ELSE
               DISPLAY "DATE BAD"
           END-IF
           IF WS-CD (5:2) >= "01" AND WS-CD (5:2) <= "12"
              AND WS-CD (9:2) <= "23" AND WS-CD (11:2) <= "59"
              AND WS-CD (13:4) NUMERIC
               DISPLAY "TIME OK"
           ELSE
               DISPLAY "TIME BAD"
           END-IF
           IF (WS-CD (17:1) = "+" OR "-" OR "0")
              AND WS-CD (18:4) NUMERIC AND WS-CD (20:2) <= "59"
               DISPLAY "ZONE OK"
           ELSE
               DISPLAY "ZONE BAD"
           END-IF
           STOP RUN.
