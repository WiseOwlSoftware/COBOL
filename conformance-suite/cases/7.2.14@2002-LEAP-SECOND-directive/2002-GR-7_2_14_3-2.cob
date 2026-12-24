      *>--- conformance-case
      *> id: 2002-GR-7_2_14_3-2
      *> rules: [2002-FMT-7.2.14.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:7.2.14.1: the directive with ON. With it ACCEPT FROM
      *> TIME, CURRENT-DATE and WHEN-COMPILED still give two digits of
      *> seconds. Whether they ever exceed 59 is the implementor's
      *> (§2002:7.2.14.3 GR2), and this test does not show it.
      *> Fails if the directive with ON is refused, or if the seconds
      *> of one of the three are no digits.
       >>LEAP-SECOND ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LEAPSEC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TIME.
          05 WS-HH PIC 99.
          05 WS-MM PIC 99.
          05 WS-SS PIC 99.
          05 WS-CC PIC 99.
       01 WS-CD PIC X(21).
       01 WS-WC PIC X(21).
       PROCEDURE DIVISION.
           ACCEPT WS-TIME FROM TIME
           IF WS-SS IS NUMERIC
              DISPLAY "TIME SECONDS NUMERIC"
           ELSE
              DISPLAY "TIME SECONDS BAD"
           END-IF
           MOVE FUNCTION CURRENT-DATE TO WS-CD
           IF WS-CD(13:2) IS NUMERIC
              DISPLAY "CURRENT-DATE SECONDS NUMERIC"
           ELSE
              DISPLAY "CURRENT-DATE SECONDS BAD"
           END-IF
           MOVE FUNCTION WHEN-COMPILED TO WS-WC
           IF WS-WC(13:2) IS NUMERIC
              DISPLAY "WHEN-COMPILED SECONDS NUMERIC"
           ELSE
              DISPLAY "WHEN-COMPILED SECONDS BAD"
           END-IF
           STOP RUN.
