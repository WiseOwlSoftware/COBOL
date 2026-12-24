      *>--- conformance-case
      *> id: suite14_column_equal_to_page_width
      *> rules: [SR-13.18.14.3-6, 2014-SR-13.18.14.2-6,
      *>    2002-SR-13.16.14.2-6]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:13.18.14.2 SR6: "Neither integer-1 nor integer-2 shall
      *> exceed the page width."
      *> The page width is 12. A column number of 12 and a relative
      *> column of PLUS 12 do not exceed it, so both are accepted and
      *> print in the last column.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1PQVK71.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "W1PQVK71R".
           SELECT CHK ASSIGN TO "W1PQVK71R".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01 WS-EOF PIC X VALUE "N".
       01 WS-I PIC 99 VALUE 0.
       01 WS-L PIC X(60).
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 10 LINES 12 COLUMNS.
       01  D1 TYPE DE.
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X VALUE "A".
               05  COLUMN 12 PIC X VALUE "B".
           03  LINE PLUS 1.
               05  COLUMN PLUS 12 PIC X VALUE "C".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R1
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
               DISPLAY "[" WS-L(1:13) "]"
           END-IF
           MOVE SPACES TO WS-L
           MOVE 0 TO WS-I
           CONTINUE.
