      *>--- conformance-case
      *> id: rw85-sum-counter-sign-and-edited-size
      *> rules: [1985-GR-XIII.3.19.4-1, 1985-GR-XIII.3.19.4-2,
      *>    1985-GR-XIII.3.20.4-11]
      *> accept: [85]
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.19.4 GR1: the sum counter is "a compiler-
      *> generated numeric data item with an operational sign"; for an
      *> alphanumeric edited item (c.) its size is that of the item
      *> "excluding any editing characters", and it is an integer. SG
      *> has the item PIC 999 and the addends 5 and -9: moved to a
      *> signed item it is -4. ED has the item XX/XX, so its counter
      *> has 4 digits: 99 eleven times is 1089, which the move to the
      *> item edits to 10/89. Fails if the counter has no sign (4), or
      *> five digits (01/08).
      *> a. and b.: the counter of a numeric item has the size of the
      *> item, and that of a numeric edited item "the number of digit
      *> positions of that data item". CN has the item 9(4) and CE the
      *> item ZZ,ZZ9. After two details both are 198; moved to an
      *> alphanumeric item they give four and five digits. Fails if a
      *> counter has 18 digits or if the comma is counted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85AB03.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-CR ARE 11 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "SE85AB03.TXT".
           SELECT CHK ASSIGN TO "SE85AB03.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-END  PIC X VALUE "N".
       01  WS-I    PIC 99 VALUE ZERO.
       01  WS-LINE PIC X(30) VALUE SPACES.
       01  WS-X    PIC X(20).
       01  WS-A    PIC S9.
       01  WS-B    PIC 99 VALUE 99.
       01  WS-SG   PIC -99.
       REPORT SECTION.
       RD  R1 CONTROL IS FINAL.
       01  DE-1 TYPE DE.
           02  D-N PIC 99 SOURCE WS-B.
       01  TYPE CF FINAL LINE PLUS 1.
           02  SG COLUMN 1 PIC 999 SUM WS-A.
           02  ED COLUMN 5 PIC XX/XX SUM WS-B.
           02  CN COLUMN 11 PIC 9(4) SUM WS-B.
           02  CE COLUMN 16 PIC ZZ,ZZ9 SUM WS-B.
       PROCEDURE DIVISION.
       P-1.
           OPEN OUTPUT PRT.
           INITIATE R1.
           MOVE 5 TO WS-A.
           GENERATE DE-1.
           MOVE -9 TO WS-A.
           GENERATE DE-1.
           MOVE SG TO WS-SG.
           DISPLAY "SUM COUNTER " WS-SG.
           MOVE CN TO WS-X.
           DISPLAY "NUMERIC [" WS-X "]".
           MOVE CE TO WS-X.
           DISPLAY "EDITED  [" WS-X "]".
           MOVE 1 TO WS-A.
           PERFORM 9 TIMES
               GENERATE DE-1
           END-PERFORM.
           TERMINATE R1.
           CLOSE PRT.
           PERFORM READ-BACK.
           STOP RUN.
       TAKE-LINE.
           IF WS-LINE NOT = SPACES
               DISPLAY "[" WS-LINE (1:21) "]"
           END-IF.
       READ-BACK.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-END = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-END
                   NOT AT END PERFORM TAKE-CHARACTER
               END-READ
           END-PERFORM.
           CLOSE CHK.
       TAKE-CHARACTER.
           IF CHK-REC = SYM-LF
               PERFORM TAKE-LINE
               MOVE SPACES TO WS-LINE
               MOVE ZERO TO WS-I
           ELSE
               IF CHK-REC NOT = SYM-CR
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE (WS-I:1)
               END-IF
           END-IF.
