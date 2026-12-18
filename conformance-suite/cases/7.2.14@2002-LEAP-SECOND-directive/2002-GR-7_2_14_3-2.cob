      *>--- conformance-case
      *> id: 2002-GR-7_2_14_3-2
      *> rules: [2002-GR-7.2.14.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.14.3 GR2 (LEAP-SECOND directive). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: With >>LEAP-SECOND ON, does this implementation report
      *> seconds values above 59 from ACCEPT TIME, CURRENT-DATE and
      *> WHEN-COMPILED, and how could a program observe it? Placed from
      *> the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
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
