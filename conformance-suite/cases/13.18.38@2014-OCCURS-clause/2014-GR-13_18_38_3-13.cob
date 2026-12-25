      *>--- conformance-case
      *> id: 2014-GR-13_18_38_3-13
      *> rules: [2014-GR-13.18.38.3-13, GR-13.18.38.4-13,
      *>    2002-GR-13.16.36.3-13]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:13.18.38.3 GR13 (OCCURS clause). "If the
      *> DEPENDING phrase is specified, the value of data-name-1 is
      *> evaluated just before the processing for the first LINE clause
      *> of the report group."
      *> The USE BEFORE REPORTING procedure of the detail runs before
      *> that, so the 1 it moves to WS-N counts and one Z is printed.
      *> Fails if the number is taken when the GENERATE statement
      *> starts: WS-N is 3 then, and the line is Z Z Z.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPT1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "rpt.txt".
           SELECT CHK ASSIGN TO "rpt.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       01  WS-I PIC 99 VALUE 0.
       01  WS-LINE PIC X(40) VALUE SPACES.
       01 WS-N PIC 9 VALUE 3.
       REPORT SECTION.
       RD  R PAGE LIMIT 40 LINES.
       01  DET TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X OCCURS 1 TO 4 DEPENDING ON WS-N STEP 2
               VALUE "Z".
       PROCEDURE DIVISION.
       DECLARATIVES.
       U SECTION.
           USE BEFORE REPORTING DET.
       U-P.
           MOVE 1 TO WS-N.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R.
           GENERATE DET.
           TERMINATE R.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           PERFORM SHOW-LINE.
           STOP RUN.
       TAKE-BYTE.
           IF CHK-REC = X"0A"
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = X"0D"
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE (WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-I > 0
               DISPLAY "[" WS-LINE (1:WS-I) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
