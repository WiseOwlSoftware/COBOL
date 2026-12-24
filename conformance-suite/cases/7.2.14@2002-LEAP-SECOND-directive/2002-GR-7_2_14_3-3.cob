      *>--- conformance-case
      *> id: 2002-GR-7_2_14_3-3
      *> rules: [2002-GR-7.2.14.3-3]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:7.2.14.3 GR3: with OFF specified, no value above 59 is
      *> reported in the seconds position by ACCEPT FROM TIME, CURRENT-DATE
      *> or WHEN-COMPILED. No program can force a leap second, so this is the
      *> invariant on all three sources;
      *> LeapSecondReportedSecondsPinTests pins the run-time two at the last
      *> tick before a leap second.
       >>LEAP-SECOND OFF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W6LEAP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TIME.
          05 WS-HH PIC 99.
          05 WS-MM PIC 99.
          05 WS-SS PIC 99.
          05 WS-CC PIC 99.
       01 WS-CD PIC X(21).
       01 WS-WC PIC X(21).
       01 WS-N PIC 99.
       PROCEDURE DIVISION.
           ACCEPT WS-TIME FROM TIME
           IF WS-SS <= 59
              DISPLAY "TIME OK"
           END-IF
           MOVE FUNCTION CURRENT-DATE TO WS-CD
           MOVE WS-CD(13:2) TO WS-N
           IF WS-N <= 59
              DISPLAY "CURRENT-DATE OK"
           END-IF
           MOVE FUNCTION WHEN-COMPILED TO WS-WC
           MOVE WS-WC(13:2) TO WS-N
           IF WS-N <= 59
              DISPLAY "WHEN-COMPILED OK"
           END-IF
           STOP RUN.
