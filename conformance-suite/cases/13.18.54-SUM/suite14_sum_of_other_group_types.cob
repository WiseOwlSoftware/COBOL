      *>--- conformance-case
      *> id: suite14_sum_of_other_group_types
      *> rules: [SR-13.18.54.3-4, 2014-SR-13.18.54.2-4,
      *>    2002-SR-13.16.52.2-3]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:13.18.54.2 SR4: "only the following combinations of
      *> report types of each report group are permitted"
      *> DA is an item of the detail D1. A different detail, a page
      *> footing and a report footing may each sum it. D2 is generated
      *> after 5 and 7, the footings are printed at the end, after 30
      *> too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WB8WQUM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "WB8WQUMR".
           SELECT CHK ASSIGN TO "WB8WQUMR".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01 WS-EOF PIC X VALUE "N".
       01 WS-I PIC 99 VALUE 0.
       01 WS-L PIC X(60).
       01 WS-A PIC 99 VALUE 5.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 10 LINES HEADING 1 FIRST DETAIL 2
           LAST DETAIL 7 FOOTING 8.
       01  D1 TYPE DE LINE PLUS 1.
           05  DA COLUMN 1 PIC 99 SOURCE WS-A.
       01  D2 TYPE DE LINE PLUS 1.
           05  COLUMN 1 PIC X VALUE "D".
           05  COLUMN 3 PIC 999 SUM DA.
       01  TYPE PF LINE 9.
           05  COLUMN 1 PIC X VALUE "P".
           05  COLUMN 3 PIC 999 SUM DA.
       01  TYPE RF LINE PLUS 1.
           05  COLUMN 1 PIC X VALUE "R".
           05  COLUMN 3 PIC 999 SUM DA.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R1
           GENERATE D1
           MOVE 7 TO WS-A
           GENERATE D1
           GENERATE D2
           MOVE 30 TO WS-A
           GENERATE D1
           TERMINATE R1
           CLOSE PRT
           MOVE SPACES TO WS-L
           MOVE 0 TO WS-I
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
           ELSE
               IF CHK-REC NOT = X"0D" AND CHK-REC NOT = X"0C"
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-L(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-L NOT = SPACES
               DISPLAY "[" WS-L(1:5) "]"
           END-IF
           MOVE SPACES TO WS-L
           MOVE 0 TO WS-I
           CONTINUE.
