      *>--- conformance-case
      *> id: 2014-GR-13_18_57_3-6
      *> rules: [2014-GR-13.18.57.3-6, 2014-GR-14.9.42.3-2]
      *> accept: [2014]
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.57.3 GR6 (TYPE clause). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r14 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> portable: unverified (reads the report file back)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D2014GR13185736.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "D2014GR13185736.TXT".
           SELECT CHK ASSIGN TO "D2014GR13185736.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       01  WS-BYTE PIC X.
       01  WS-I PIC 99 VALUE 0.
       01  WS-LN PIC 99 VALUE 0.
       01  WS-LINE PIC X(20) VALUE SPACES.
       REPORT SECTION.
       RD  R CONTROL IS FINAL PAGE LIMIT 10 LINES HEADING 1
           FIRST DETAIL 3 FOOTING 8.
       01  CH1 TYPE CH FINAL LINE PLUS 1.
           03  COLUMN 1 PIC X(3) VALUE "CH1".
       01  DE1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(3) VALUE "DE1".
       01  CF1 TYPE CF FINAL LINE PLUS 1.
           03  COLUMN 1 PIC X(3) VALUE "CF1".
       01  PF1 TYPE PF LINE 9.
           03  COLUMN 1 PIC X(3) VALUE "PF1".
       01  RF1 TYPE RF LINE PLUS 1.
           03  COLUMN 1 PIC X(3) VALUE "RF1".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R.
           GENERATE DE1.
           TERMINATE R.
           DISPLAY "T1".
           INITIATE R.
           TERMINATE R.
           DISPLAY "T2".
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE CHK-REC TO WS-BYTE
                       PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           IF WS-I > 0
               PERFORM SHOW-LINE
           END-IF.
           STOP RUN.
       TAKE-BYTE.
           EVALUATE TRUE
               WHEN WS-BYTE = X"0A"
                   PERFORM SHOW-LINE
               WHEN WS-BYTE = X"0C"
                   IF WS-I > 0
                       PERFORM SHOW-LINE
                   END-IF
                   DISPLAY "(page)"
                   MOVE 0 TO WS-LN
               WHEN WS-BYTE = X"0D"
                   CONTINUE
               WHEN OTHER
                   ADD 1 TO WS-I
                   MOVE WS-BYTE TO WS-LINE(WS-I:1)
           END-EVALUATE.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           IF WS-LINE NOT = SPACES
               DISPLAY "LINE " WS-LN " [" WS-LINE(1:6) "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
