      *>--- conformance-case
      *> id: AR-15_38_3-2
      *> rules: [AR-15.38.3-2, RV-15.6-T21.32, RV-15.38.1-T1.1,
      *>    2014-FMT-15.34.1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:15.38.3 AR2 (FORMATTED-CURRENT-DATE function). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FCDT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-DT  PIC X(19).
       01 WS-LEN PIC 99.
       01  WS-LEN-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE FUNCTION FORMATTED-CURRENT-DATE
                ("YYYY-MM-DDThh:mm:ss")
             TO WS-DT
           DISPLAY WS-DT(5:1) WS-DT(8:1) WS-DT(11:1)
                   WS-DT(14:1) WS-DT(17:1)
           IF WS-DT(1:4) IS NUMERIC AND WS-DT(12:2) IS NUMERIC
              DISPLAY "DIGITS OK"
           ELSE
              DISPLAY "DIGITS BAD"
           END-IF
           MOVE FUNCTION LENGTH
                (FUNCTION FORMATTED-CURRENT-DATE
                   ("YYYYMMDDThhmmss"))
             TO WS-LEN
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY WS-LEN-E
           STOP RUN.
