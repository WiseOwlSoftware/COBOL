      *>--- conformance-case
      *> id: 2014-GR-13_18_57_3-7
      *> rules: [2014-GR-13.18.57.3-7, 2014-FMT-13.18.16.1]
      *> accept: [2014]
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.57.3 GR7 (TYPE clause). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r14 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> portable: unverified (reads the report file back)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D2014GR13185737AHIGHER.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "D2014GR13185737AHIGHER.TXT".
           SELECT CHK ASSIGN TO "D2014GR13185737AHIGHER.TXT".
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
       01  YR PIC 9 VALUE 1.
       01  MO PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R CONTROLS ARE YR MO PAGE LIMIT 12 LINES HEADING 1
           FIRST DETAIL 2.
       01  HY TYPE CH YR LINE 2.
           03  COLUMN 1 PIC X(2) VALUE "HY".
       01  HM TYPE CH MO OR PAGE LINE PLUS 1.
           03  COLUMN 1 PIC X(2) VALUE "HM".
       01  DE1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(3) VALUE "DE1".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R.
           GENERATE DE1.
           TERMINATE R.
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
