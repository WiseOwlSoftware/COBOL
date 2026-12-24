      *>--- conformance-case
      *> id: suite14_implied_picture_national_length
      *> rules: [SR-13.15.3-14, 2014-SR-13.15.2-14]
      *> accept: {from: 2014}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:13.15.2 SR14c: "If the literal is national, 'PICTURE
      *> N(length)'"
      *> The VALUE clause has the national literal N"XY" and the entry
      *> no PICTURE clause, so PICTURE N(2) is implied. The next item
      *> follows in the column after it: the line is the one that an
      *> explicit N(2) gives, and not the one of N(3). How many columns
      *> a national character takes is the implementor's, so the program
      *> compares the lines.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WDBAN82.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "WDBAN82R".
           SELECT CHK ASSIGN TO "WDBAN82R".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01 WS-EOF PIC X VALUE "N".
       01 WS-I PIC 99 VALUE 0.
       01 WS-L PIC X(60).
       01 WS-L1 PIC X(60).
       01 WS-N PIC 9 VALUE 0.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 10 LINES.
       01  D1 TYPE DE.
           03  LINE PLUS 1.
               05  COLUMN 1 VALUE N"XY".
               05  COLUMN PLUS 1 VALUE "Q".
           03  LINE PLUS 1.
               05  COLUMN 1 PIC N(2) VALUE N"XY".
               05  COLUMN PLUS 1 PIC X VALUE "Q".
           03  LINE PLUS 1.
               05  COLUMN 1 PIC N(3) VALUE N"XY".
               05  COLUMN PLUS 1 PIC X VALUE "Q".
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
               ADD 1 TO WS-N
               EVALUATE WS-N
                   WHEN 1 MOVE WS-L TO WS-L1
                   WHEN 2
                       IF WS-L = WS-L1 DISPLAY "SAME AS N(2)"
                       ELSE DISPLAY "NOT N(2)" END-IF
                   WHEN 3
                       IF WS-L = WS-L1 DISPLAY "SAME AS N(3)"
                       ELSE DISPLAY "NOT N(3)" END-IF
               END-EVALUATE
           END-IF
           MOVE SPACES TO WS-L
           MOVE 0 TO WS-I
           CONTINUE.
