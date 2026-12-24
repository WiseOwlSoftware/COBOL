      *>--- conformance-case
      *> id: 2014-GR-14_9_42_3-5
      *> rules: [2014-GR-14.9.42.3-5]
      *> accept: [2014]
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.42.3 GR5 (TERMINATE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r21 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-REPORT-COLUMN-OVERLAP CHECKING ON
       >>TURN EC-REPORT-LINE-OVERLAP CHECKING ON
       >>TURN EC-REPORT-PAGE-WIDTH CHECKING ON
      * header: portable: unverified (reads the report file back)
      * COLUMN GR4 and LINE GR3 leave the overlapping item and line
      * undefined, so only the item after the first overlap (column 6
      * of line 5) and the line after the second (Z) are shown.
      * The width exception has a defined result (COLUMN GR5): the
      * line is truncated and printed, and the next line follows.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TGR5.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D SYM-X0C ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "tgr5.txt".
           SELECT CHK ASSIGN TO "tgr5.txt".
       DATA DIVISION.
       FILE SECTION.
       FD PRT REPORT IS R1.
       FD CHK.
       01 CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01 WS-ON PIC 9 VALUE 1.
       01 WS-TWO PIC 9 VALUE 1.
       01 WS-EOF PIC X VALUE "N".
       01 WS-LINE PIC X(10) VALUE SPACES.
       01 WS-I PIC 99 VALUE 0.
       REPORT SECTION.
       RD R1 CONTROL IS FINAL PAGE LIMIT 20 LINES 8 COLUMNS.
       01 DE1 TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X VALUE "D".
       01 TYPE CF FINAL.
          02 LINE 5.
             03 COLUMN 2 PIC XXX VALUE "AAA" PRESENT WHEN WS-ON = 1.
             03 COLUMN 3 PIC X VALUE "B" PRESENT WHEN WS-TWO = 1.
             03 COLUMN 6 PIC X VALUE "C".
          02 LINE 9 PRESENT WHEN WS-ON = 1.
             03 COLUMN 1 PIC X VALUE "N".
          02 LINE 8 PRESENT WHEN WS-TWO = 1.
             03 COLUMN 1 PIC X VALUE "O".
          02 LINE PLUS 1.
             03 COLUMN 1 PIC X VALUE "Z".
          02 LINE PLUS 1.
             03 COLUMN PLUS 1 PIC X(4) VALUE "WXYZ"
                PRESENT WHEN WS-ON = 1.
             03 COLUMN PLUS 2 PIC X(4) VALUE "1234"
                PRESENT WHEN WS-TWO = 1.
          02 LINE PLUS 1.
             03 COLUMN 1 PIC X VALUE "Y".
       PROCEDURE DIVISION.
       DECLARATIVES.
       NF SECTION.
           USE AFTER EXCEPTION CONDITION EC-REPORT-COLUMN-OVERLAP
               EC-REPORT-LINE-OVERLAP EC-REPORT-PAGE-WIDTH.
       NF-P.
           DISPLAY "EC " FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R1
           GENERATE DE1
           TERMINATE R1
           CLOSE PRT
           OPEN INPUT CHK
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM
           CLOSE CHK
           STOP RUN.
       TAKE-BYTE.
           IF CHK-REC = SYM-X0A
               PERFORM SHOW-LINE
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           ELSE
               IF CHK-REC NOT = SYM-X0D AND CHK-REC NOT = SYM-X0C
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-LINE(6:1) = "C" DISPLAY "NEXT ITEM C" END-IF
           IF WS-LINE(1:1) = "Z" DISPLAY "NEXT LINE Z" END-IF
           IF WS-LINE(1:1) = "W" DISPLAY "[" WS-LINE "]" END-IF
           IF WS-LINE(1:1) = "Y" DISPLAY "NEXT LINE Y" END-IF.
