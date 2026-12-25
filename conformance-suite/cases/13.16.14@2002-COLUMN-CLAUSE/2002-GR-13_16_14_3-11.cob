      *>--- conformance-case
      *> id: 2002-GR-13_16_14_3-11
      *> rules: [GR-13.18.14.4-11, 2002-GR-13.16.14.3-11,
      *>    2014-GR-13.18.14.3-11]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.14.3 GR11: "If an entry containing a LINE clause
      *> has no subordinate entry defining a printable item, the
      *> resultant report line will be blank." The second of four LINE
      *> clauses has no entry under it, and the third has one without a
      *> COLUMN clause, which defines no printable item (GR1). The lines
      *> are 2 to 5, so LINE-COUNTER is 5 after the group: each of the
      *> two entries has a line.
      *> The program reads the print file back and shows each line that
      *> is not blank, without the characters that end a line or a
      *> page: only the first and the fourth are shown.
      *> §2023:13.18.14.4 GR11 and §2014:13.18.14.3 GR11 are the same.
      *> Fails if one of the two entries has no line, or if anything is
      *> printed on its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWBLANK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-FF SYM-CR
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "RWBLANK.TXT".
           SELECT CHK ASSIGN TO "RWBLANK.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(8) VALUE SPACES.
       01  W-HID   PIC X(3) VALUE "HID".
       REPORT SECTION.
       RD  R PAGE LIMIT 60 LINES.
       01  D TYPE DETAIL.
           03  LINE 2.
               05  COLUMN 1 PIC X(3) VALUE "AAA".
           03  LINE PLUS 1.
           03  LINE PLUS 1.
               05  PIC X(3) SOURCE W-HID.
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X(3) VALUE "BBB".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R.
           GENERATE D.
           IF LINE-COUNTER = 5
               DISPLAY "FOUR LINES"
           ELSE
               DISPLAY "NOT FOUR LINES"
           END-IF.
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
           EVALUATE TRUE
               WHEN CHK-REC = SYM-LF OR SYM-FF OR SYM-CR
                   PERFORM SHOW-LINE
               WHEN OTHER
                   ADD 1 TO WS-I
                   IF WS-I NOT > 8
                       MOVE CHK-REC TO WS-LINE (WS-I:1)
                   END-IF
           END-EVALUATE.
       SHOW-LINE.
           IF WS-LINE NOT = SPACES
               DISPLAY "[" WS-LINE "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
