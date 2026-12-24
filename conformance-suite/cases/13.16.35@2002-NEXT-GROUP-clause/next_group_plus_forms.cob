      *>--- conformance-case
      *> id: next_group_plus_forms
      *> rules: [2002-SR-13.16.35.2-2]
      *> accept: [2002]
      *> requires: [A.1-159]
      *> source-format: fixed
      *>---
      *> §2002:13.16.35.2 SR2: "PLUS and + are synonyms". The
      *> program reads the print file back and shows each line that
      *> is not blank; the characters that end a line or a page are
      *> dropped. Column 1 shows LINE-COUNTER, column 4 PAGE-
      *> COUNTER, column 6 the group.
      *> A is a detail with NEXT GROUP PLUS 2 and B one with NEXT
      *> GROUP + 2; "integer-2 is added to LINE-COUNTER" after each
      *> (§2002:13.16.35.3 GR4b), so the group after it, one line
      *> further, is three lines below: A 1, C 4, B 5, C 8.
      *> Fails if either form is read as an absolute NEXT GROUP 2
      *> or is dropped.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NXGPLS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "NXGPLS.TXT".
           SELECT CHK ASSIGN TO "NXGPLS.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  W-X     PIC X     VALUE "C".
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 999   VALUE 0.
       01  WS-LINE PIC X(8) VALUE SPACES.
       REPORT SECTION.
       RD  R PAGE LIMIT IS 40 LINES.
       01  DA TYPE DETAIL NEXT GROUP PLUS 2.
           03  LINE PLUS 1.
               05  COLUMN 1 PIC 99 SOURCE LINE-COUNTER.
               05  COLUMN 4 PIC 9 SOURCE PAGE-COUNTER.
               05  COLUMN 6 PIC X VALUE "A".
       01  DB TYPE DETAIL NEXT GROUP + 2.
           03  LINE PLUS 1.
               05  COLUMN 1 PIC 99 SOURCE LINE-COUNTER.
               05  COLUMN 4 PIC 9 SOURCE PAGE-COUNTER.
               05  COLUMN 6 PIC X VALUE "B".
       01  DC TYPE DETAIL.
           03  LINE PLUS 1.
               05  COLUMN 1 PIC 99 SOURCE LINE-COUNTER.
               05  COLUMN 4 PIC 9 SOURCE PAGE-COUNTER.
               05  COLUMN 6 PIC X SOURCE W-X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R.
       GENERATE DA.
       GENERATE DC.
       GENERATE DB.
       GENERATE DC.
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
               WHEN CHK-REC = SYM-X0A OR SYM-X0C OR SYM-X0D
                   PERFORM SHOW-LINE
               WHEN OTHER
                   ADD 1 TO WS-I
                   IF WS-I NOT > 8
                       MOVE CHK-REC TO WS-LINE(WS-I:1)
                   END-IF
           END-EVALUATE.
       SHOW-LINE.
           IF WS-LINE NOT = SPACES
               DISPLAY "[" WS-LINE "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
