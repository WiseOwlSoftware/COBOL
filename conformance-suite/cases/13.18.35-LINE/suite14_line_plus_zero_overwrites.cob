      *>--- conformance-case
      *> id: suite14_line_plus_zero_overwrites
      *> rules: [GR-13.18.35.4-3, 2014-GR-13.18.35.3-3,
      *>    2002-GR-13.16.33.3-3]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:13.18.35.3 GR3: "the nonspace characters of a relative
      *> line specified with an integer-2 of zero will overwrite the
      *> corresponding characters of the preceding line"
      *> The second line is relative with the integer zero, so it is
      *> printed over the first: its nonspace characters X and Z replace
      *> C and E, its space leaves D. No overlap condition exists.
       >>TURN EC-REPORT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W40PF9N.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "W40PF9NR".
           SELECT CHK ASSIGN TO "W40PF9NR".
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
       RD  R1 PAGE LIMIT IS 10 LINES.
       01  D1 TYPE DE.
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X(7) VALUE "ABCDEFG".
           03  LINE PLUS 0.
               05  COLUMN 3 PIC X(3) VALUE "X Z".
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X(3) VALUE "END".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R1
           GENERATE D1
           IF FUNCTION EXCEPTION-STATUS = SPACES
               DISPLAY "NO EXCEPTION"
           END-IF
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
               DISPLAY "[" WS-L(1:7) "]"
           END-IF
           MOVE SPACES TO WS-L
           MOVE 0 TO WS-I
           CONTINUE.
