      *>--- conformance-case
      *> id: pb9610_line_above_the_line_before_it
      *> rules: [GR-13.18.35.4-7, GR-13.18.35.4-1, GR-13.18.35.4-3,
      *>    SR-13.18.35.3-6, 2014-GR-13.18.35.3-7, 2014-GR-13.18.35.3-1,
      *>    2014-GR-13.18.35.3-3, 2014-SR-13.18.35.2-6,
      *>    2002-GR-13.16.33.3-7, 2002-GR-13.16.33.3-1,
      *>    2002-GR-13.16.33.3-3, 2002-SR-13.16.33.2-6]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.35.3 SR6 a): "If any two or more absolute lines
      *> are defined using line numbers that are not in increasing
      *> numerical order, they shall each be subject to a different
      *> PRESENT WHEN clause." So LINE 5 and then LINE 3 are legal,
      *> and both are present here. §2023:13.18.35.4 GR7 a): "the
      *> new line number is given by integer-1", and the line is
      *> "printed on the page at that vertical location": P stands
      *> on line 3, above F on line 5. The relative line takes 3 + 1
      *> (GR7 b), so LINE-COUNTER ends at 4 (GR1, "the most recent
      *> line to have been printed"). The three lines have three
      *> numbers, so none overlaps another (GR3) and no condition
      *> exists. The second group starts at 4 + 3. A compiler that
      *> prints in the order of description shows F first; one that
      *> takes the order for an overlap shows its condition.
       >>TURN EC-REPORT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9610A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB9610AR".
           SELECT CHK ASSIGN TO "PB9610AR".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-A PIC 9 VALUE 1.
       01  WS-B PIC 9 VALUE 1.
       01  WS-EOF PIC X VALUE "N".
       01  WS-I PIC 99 VALUE 0.
       01  WS-L PIC X(8) VALUE SPACES.
       01  WS-N PIC 99 VALUE 1.
       01  WS-NE PIC Z9.
       01  WS-LC PIC Z9.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 2
           LAST DETAIL 15 FOOTING 18.
       01  D1 TYPE DE.
           02  LINE 5 PRESENT WHEN WS-A = 1.
               03  COLUMN 1 PIC X(4) VALUE "FIVE".
           02  LINE 3 PRESENT WHEN WS-B = 1.
               03  COLUMN 1 PIC X(5) VALUE "THREE".
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(4) VALUE "NEXT".
       01  D2 TYPE DE.
           02  LINE PLUS 3.
               03  COLUMN 1 PIC X(5) VALUE "GROUP".
       PROCEDURE DIVISION.
       DECLARATIVES.
       RW SECTION.
           USE AFTER EXCEPTION CONDITION EC-REPORT.
       RW-P.
           DISPLAY "EXCEPTION " FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R1
           GENERATE D1
           MOVE LINE-COUNTER TO WS-LC
           DISPLAY "LINE-COUNTER " WS-LC
           GENERATE D2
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
           PERFORM SHOW-LINE
           STOP RUN.
       TAKE-BYTE.
           IF CHK-REC = X"0A"
               PERFORM SHOW-LINE
               ADD 1 TO WS-N
           ELSE
               IF CHK-REC NOT = X"0D" AND CHK-REC NOT = X"0C"
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-L(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-L NOT = SPACES
               MOVE WS-N TO WS-NE
               DISPLAY WS-NE " " WS-L
           END-IF
           MOVE SPACES TO WS-L
           MOVE 0 TO WS-I.
