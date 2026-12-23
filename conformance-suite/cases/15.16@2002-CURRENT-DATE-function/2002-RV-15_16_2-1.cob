      *>--- conformance-case
      *> id: 2002-RV-15_16_2-1
      *> rules: [2002-RV-15.16.2-1, 2014-RV-15.18-p1, 2014-FMT-15.18.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:15.16.2 RV1 (CURRENT-DATE function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CDT.
          05 CD-YEAR  PIC 9(4).
          05 CD-MONTH PIC 9(2).
          05 CD-DAY   PIC 9(2).
          05 CD-HOUR  PIC 9(2).
          05 CD-MIN   PIC 9(2).
          05 CD-SEC   PIC 9(2).
          05 CD-HUND  PIC 9(2).
          05 CD-SIGN  PIC X.
          05 CD-OFF.
             10 CD-OH PIC 9(2).
             10 CD-OM PIC 9(2).
       01 OK-FLAG PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION CURRENT-DATE TO WS-CDT
           IF CD-YEAR IS NUMERIC
              DISPLAY "YEAR OK"
           ELSE
              DISPLAY "YEAR BAD"
           END-IF
           MOVE "N" TO OK-FLAG
           IF CD-MONTH IS NUMERIC
              IF CD-MONTH >= 1 AND CD-MONTH <= 12
                 MOVE "Y" TO OK-FLAG
              END-IF
           END-IF
           IF OK-FLAG = "Y"
              DISPLAY "MONTH OK"
           ELSE
              DISPLAY "MONTH BAD"
           END-IF
           MOVE "N" TO OK-FLAG
           IF CD-DAY IS NUMERIC
              IF CD-DAY >= 1 AND CD-DAY <= 31
                 MOVE "Y" TO OK-FLAG
              END-IF
           END-IF
           IF OK-FLAG = "Y"
              DISPLAY "DAY OK"
           ELSE
              DISPLAY "DAY BAD"
           END-IF
           MOVE "N" TO OK-FLAG
           IF CD-HOUR IS NUMERIC
              IF CD-HOUR <= 23
                 MOVE "Y" TO OK-FLAG
              END-IF
           END-IF
           IF OK-FLAG = "Y"
              DISPLAY "HOUR OK"
           ELSE
              DISPLAY "HOUR BAD"
           END-IF
           MOVE "N" TO OK-FLAG
           IF CD-MIN IS NUMERIC
              IF CD-MIN <= 59
                 MOVE "Y" TO OK-FLAG
              END-IF
           END-IF
           IF OK-FLAG = "Y"
              DISPLAY "MINUTE OK"
           ELSE
              DISPLAY "MINUTE BAD"
           END-IF
           IF CD-SEC IS NUMERIC
              DISPLAY "SECOND OK"
           ELSE
              DISPLAY "SECOND BAD"
           END-IF
           IF CD-HUND IS NUMERIC
              DISPLAY "HUNDREDTHS OK"
           ELSE
              DISPLAY "HUNDREDTHS BAD"
           END-IF
           MOVE "N" TO OK-FLAG
           EVALUATE CD-SIGN
              WHEN "0"
                 IF CD-OFF = "0000"
                    MOVE "Y" TO OK-FLAG
                 END-IF
              WHEN "+"
                 IF CD-OH IS NUMERIC AND CD-OM IS NUMERIC
                    IF CD-OH <= 13 AND CD-OM <= 59
                       MOVE "Y" TO OK-FLAG
                    END-IF
                 END-IF
              WHEN "-"
                 IF CD-OH IS NUMERIC AND CD-OM IS NUMERIC
                    IF CD-OH <= 12 AND CD-OM <= 59
                       MOVE "Y" TO OK-FLAG
                    END-IF
                 END-IF
           END-EVALUATE
           IF OK-FLAG = "Y"
              DISPLAY "OFFSET OK"
           ELSE
              DISPLAY "OFFSET BAD"
           END-IF
           STOP RUN.
