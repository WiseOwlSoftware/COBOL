      *>--- conformance-case
      *> id: suite23_filler_and_unnamed_report_items
      *> rules: [FMT-13.18.20.2, SR-13.18.20.3-2, SR-13.18.20.3-3,
      *>    GR-13.18.20.4-1, 2014-GR-13.18.20.3-1,
      *>    2002-GR-13.16.18.3-1, 2002-SR-13.16.18.2-2,
      *>    2014-SR-13.18.20.2-3, 2002-SR-13.13.2-2, 2014-SR-13.15.2-2,
      *>    SR-13.15.3-2, 2002-SR-13.16.18.2-1, 2014-SR-13.18.20.2-2]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.20.3 SR2: an entry with no entry-name clause is a
      *> FILLER; SR3: with the clause it has a data-name or FILLER;
      *> §2023:13.18.20.4 GR1: FILLER may name a data or a report
      *> item.
      *> The data record has a named item, a FILLER and an unnamed one.
      *> INITIALIZE without the FILLER phrase leaves a FILLER as it is
      *> so the unnamed item keeps its text like the item written
      *> FILLER, and FILLER of the statement clears both. The report
      *> has a FILLER at level 1, and named, FILLER and unnamed
      *> printable items; the program reads the print file back and
      *> shows each line that is not blank.
      *> Fails if an unnamed entry is refused, is initialized like a
      *> named one, or is not printed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23FILL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "S23FILL.TXT".
           SELECT CHK ASSIGN TO "S23FILL.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  G.
           05  NAMED  PIC X(3) VALUE "abc".
           05  FILLER PIC X(3) VALUE "def".
           05         PIC X(3) VALUE "ghi".
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(12) VALUE SPACES.
       REPORT SECTION.
       RD  R PAGE LIMIT 10 LINES HEADING 1 FIRST DETAIL 3.
       01  FILLER TYPE PAGE HEADING.
           03  LINE 1.
               05  FILLER COLUMN 1 PIC X(3) VALUE "HDR".
       01  D1 TYPE DE.
           03  LINE 3.
               05  R-NAME COLUMN 1 PIC X VALUE "N".
               05  FILLER COLUMN 3 PIC X VALUE "F".
               05         COLUMN 5 PIC X VALUE "U".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "VALUES     [" G "]".
           INITIALIZE G.
           DISPLAY "INITIALIZE [" G "]".
           INITIALIZE G WITH FILLER.
           DISPLAY "FILLER TOO [" G "]".
           OPEN OUTPUT PRT.
           INITIATE R.
           GENERATE D1.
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
                   IF WS-I NOT > 12
                       MOVE CHK-REC TO WS-LINE (WS-I:1)
                   END-IF
           END-EVALUATE.
       SHOW-LINE.
           IF WS-LINE NOT = SPACES
               DISPLAY "[" WS-LINE "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
