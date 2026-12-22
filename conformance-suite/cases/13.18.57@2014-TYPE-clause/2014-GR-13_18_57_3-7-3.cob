      *>--- conformance-case
      *> id: 2014-GR-13_18_57_3-7-3
      *> rules: [2014-GR-13.18.57.3-7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.57.3 GR7 (TYPE clause). A refusal: the rule forbids
      *> line 32 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL2199 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r14 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> portable: unverified (reads the report file back)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR7DA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "GR7DA.TXT".
           SELECT CHK ASSIGN TO "GR7DA.TXT".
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
       01  DY PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R CONTROLS ARE YR MO DY
           PAGE LIMIT 12 LINES HEADING 1 FIRST DETAIL 2.
       01  G0 TYPE CH YR OR PAGE LINE PLUS 1.
           03  COLUMN 1 PIC X(1) VALUE "Y".
           03  COLUMN PLUS 1 PIC 9 SOURCE YR.
       01  G1 TYPE CH MO LINE PLUS 1.
           03  COLUMN 1 PIC X(1) VALUE "M".
           03  COLUMN PLUS 1 PIC 9 SOURCE MO.
       01  G2 TYPE CH DY LINE 3.
           03  COLUMN 1 PIC X(1) VALUE "A".
           03  COLUMN PLUS 1 PIC 9 SOURCE DY.
       01  G3 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(1) VALUE "D".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R.
           GENERATE G3
           MOVE 2 TO DY
           GENERATE G3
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
