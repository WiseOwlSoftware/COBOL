      *>--- conformance-case
      *> id: 2002-RV-15_80_2-1
      *> rules: [2002-RV-15.80.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.80.2 RV1 (WHEN-COMPILED function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> This runtime always supplies the UTC offset, so position 17 is
      *> + or -, never 0.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WCLAY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WC.
          05 WC-YEAR  PIC 9(4).
          05 WC-MON   PIC 99.
          05 WC-DAY   PIC 99.
          05 WC-HOUR  PIC 99.
          05 WC-MIN   PIC 99.
          05 WC-SEC   PIC 99.
          05 WC-HUN   PIC 99.
          05 WC-SIGN  PIC X.
          05 WC-OFFH  PIC 99.
          05 WC-OFFM  PIC 99.
       01 NOW.
          05 NOW-DATE PIC 9(8).
       PROCEDURE DIVISION.
           MOVE FUNCTION WHEN-COMPILED TO WC
           IF WC IS NUMERIC
               DISPLAY "UNEXPECTED SIGN FIELD NUMERIC"
           END-IF
           IF WC (1:16) IS NUMERIC AND WC (18:4) IS NUMERIC
               DISPLAY "DIGIT FIELDS OK"
           ELSE
               DISPLAY "DIGIT FIELDS BAD"
           END-IF
           IF WC-YEAR >= 2000 AND WC-MON >= 1 AND WC-MON <= 12
              AND WC-DAY >= 1 AND WC-DAY <= 31
              AND WC-HOUR <= 23 AND WC-MIN <= 59 AND WC-SEC <= 59
               DISPLAY "RANGES OK"
           ELSE
               DISPLAY "RANGES BAD"
           END-IF
           IF WC-SIGN = "+" AND WC-OFFH <= 13
              OR WC-SIGN = "-" AND WC-OFFH <= 12
              OR WC-SIGN = "0" AND WC-OFFH = 0 AND WC-OFFM = 0
               IF WC-OFFM <= 59
                   DISPLAY "OFFSET OK"
               ELSE
                   DISPLAY "OFFSET BAD"
               END-IF
           ELSE
               DISPLAY "OFFSET BAD"
           END-IF
           MOVE FUNCTION CURRENT-DATE (1:8) TO NOW-DATE
           IF FUNCTION WHEN-COMPILED (1:8) <= NOW-DATE
               DISPLAY "DATE NOT AFTER RUN DATE"
           ELSE
               DISPLAY "DATE AFTER RUN DATE"
           END-IF
           STOP RUN.
