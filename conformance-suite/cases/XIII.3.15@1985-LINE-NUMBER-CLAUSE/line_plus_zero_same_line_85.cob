      *>--- conformance-case
      *> id: line_plus_zero_same_line_85
      *> rules: [1985-SR-XIII.3.15.3-1]
      *> accept: [85]
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.15.3 SR1: "Integer-2 may be zero." The first
      *> relative line of the group is two lines after the present one,
      *> and the second is zero lines after the first: B is printed in
      *> column 3 of the line that has A in column 1. The report file
      *> is read back a character at a time; a return to the start of a
      *> line is honored, so a line that is printed over another one
      *> gives the same result. A compiler that refuses the zero, or
      *> that puts B on a line of its own, fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LNZERO85.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-CR SYM-FF ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "lnzero85.txt".
           SELECT CHK ASSIGN TO "lnzero85.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(20) VALUE SPACES.
       REPORT SECTION.
       RD  R-1 PAGE LIMIT IS 20 LINES.
       01  DE-1 TYPE DE.
           02  LINE PLUS 2.
               03  COLUMN 1 PIC X VALUE "A".
           02  LINE PLUS 0.
               03  COLUMN 3 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R-1.
           GENERATE DE-1.
           GENERATE DE-1.
           TERMINATE R-1.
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
           IF CHK-REC = SYM-LF OR CHK-REC = SYM-FF
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC = SYM-CR
                   MOVE 0 TO WS-I
               ELSE
                   ADD 1 TO WS-I
                   IF CHK-REC NOT = SPACE
                       MOVE CHK-REC TO WS-LINE(WS-I:1)
                   END-IF
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-LINE NOT = SPACES
               DISPLAY "[" WS-LINE(1:7) "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
