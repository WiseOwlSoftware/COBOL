      *>--- conformance-case
      *> id: line-counter-of-each-line-of-a-report-group-85
      *> rules: [1985-GR-XIII.3.5.6-6]
      *> accept: [85]
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.5.6 GR6: "At the time each print line is
      *> presented, the value of LINE-COUNTER represents the line
      *> number on which the print line is presented." The detail group
      *> has two lines, LINE PLUS 1 and LINE PLUS 2, and each prints
      *> LINE-COUNTER. The report is not divided into pages and
      *> LINE-COUNTER is zero after INITIATE (GR4), so the first
      *> GENERATE presents its lines on 1 and 3, the second on 4 and 6.
      *> Fails if LINE-COUNTER is set once for the group: its two lines
      *> would then print the same number.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3LCEL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-CR ARE 11 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "P3LCEL.RPT".
           SELECT CHK ASSIGN TO "P3LCEL.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(10) VALUE SPACES.
       REPORT SECTION.
       RD  R-1.
       01  DET-1 TYPE IS DETAIL.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "A".
               03  COLUMN 3 PIC 99 SOURCE LINE-COUNTER.
           02  LINE PLUS 2.
               03  COLUMN 1 PIC X VALUE "B".
               03  COLUMN 3 PIC 99 SOURCE LINE-COUNTER.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R-1.
           GENERATE DET-1.
           GENERATE DET-1.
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
           IF WS-I > 0
               PERFORM SHOW-LINE.
           STOP RUN.
       TAKE-BYTE.
           IF CHK-REC = SYM-LF
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = SYM-CR
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE (WS-I:1).
       SHOW-LINE.
           DISPLAY "[" WS-LINE (1:4) "]".
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
