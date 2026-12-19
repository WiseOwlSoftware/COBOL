      *>--- conformance-case
      *> id: GR-7_3_17_4-3
      *> rules: [GR-7.3.17.4-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.17.4 GR3 (LEAP-SECOND directive). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:7.3.17.4 GR3) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>LEAP-SECOND OFF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LEAPSEC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TIME.
          05 WS-HH    PIC 99.
          05 WS-MM    PIC 99.
          05 WS-SS    PIC 99.
          05 WS-CC    PIC 99.
       01 WS-CD.
          05 FILLER   PIC X(12).
          05 WS-CD-SS PIC 99.
          05 FILLER   PIC X(7).
       01 WS-WC.
          05 FILLER   PIC X(12).
          05 WS-WC-SS PIC 99.
          05 FILLER   PIC X(7).
       01 WS-FD.
          05 FILLER   PIC X(13).
          05 WS-FD-SS PIC 99.
       PROCEDURE DIVISION.
           ACCEPT WS-TIME FROM TIME
           IF WS-SS > 59
              DISPLAY "TIME BAD"
           ELSE
              DISPLAY "TIME OK"
           END-IF
           MOVE FUNCTION CURRENT-DATE TO WS-CD
           IF WS-CD-SS > 59
              DISPLAY "CURRENT-DATE BAD"
           ELSE
              DISPLAY "CURRENT-DATE OK"
           END-IF
           MOVE FUNCTION FORMATTED-CURRENT-DATE ("YYYYMMDDThhmmss")
             TO WS-FD
           IF WS-FD-SS > 59
              DISPLAY "FORMATTED-CURRENT-DATE BAD"
           ELSE
              DISPLAY "FORMATTED-CURRENT-DATE OK"
           END-IF
           MOVE FUNCTION WHEN-COMPILED TO WS-WC
           IF WS-WC-SS > 59
              DISPLAY "WHEN-COMPILED BAD"
           ELSE
              DISPLAY "WHEN-COMPILED OK"
           END-IF
           STOP RUN.
