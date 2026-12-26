      *>--- conformance-case
      *> id: suite23_page_width_line_truncated
      *> rules: [GR-13.18.14.4-5, GR-13.18.39.4-2, 2002-GR-13.16.14.3-5,
      *>    2002-GR-13.16.37.3-2, 2014-GR-13.18.14.3-5,
      *>    2014-GR-13.18.39.3-2, 2002-GR-14.5.12.1.5-T14.89,
      *>    2014-GR-14.6.12.1.5-T14.100, GR-14.6.13.1.6-T13.125,
      *>    2014-GR-13.18.41.3-3, GR-13.18.41.4-3]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.3-46, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.14.4 GR5: when the last printable item goes past
      *> the page width "the EC-REPORT-PAGE-WIDTH exception condition
      *> is set to exist, the report line is truncated, and the report
      *> line is printed". The page has 8 columns. The first line ends
      *> in column 8 and raises nothing; the second has an item of
      *> three characters at 7 to 9 and raises the condition. The
      *> program reads the print file back and shows each line that is
      *> not blank, without the characters that end a line or a page.
      *> §2023:13.18.39.4 GR2b: the page width "defines the maximum
      *> number of print columns that may be accommodated in any line of
      *> the report". (§2014:13.18.14.3 GR5 and 13.18.39.3 GR2,
      *> §2002:13.16.14.3 GR5 and 13.16.37.3 GR2 are the same.)
      *> Fails if the condition is not raised, if it is raised at the
      *> width itself, if the ninth character is printed, or if the
      *> line is not printed at all.
       >>TURN EC-REPORT-PAGE-WIDTH CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23PGWD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "S23PGWD.TXT".
           SELECT CHK ASSIGN TO "S23PGWD.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  W-ALL  PIC X VALUE "Y".
       01  W-ONE  PIC X VALUE "Y".
       01  WS-EOF PIC X VALUE "N".
       01  WS-I   PIC 99 VALUE 0.
       01  WS-LINE PIC X(12) VALUE SPACES.
       REPORT SECTION.
       RD  R-1 PAGE LIMIT IS 10 LINES 8 COLUMNS.
       01  DT TYPE DE LINE PLUS 1.
           03  COLUMN PLUS 1 PIC X(6) VALUE "ABCDEF"
               PRESENT WHEN W-ALL = "Y".
           03  COLUMN PLUS 1 PIC X(2) VALUE "GH"
               PRESENT WHEN W-ONE = "Y".
           03  COLUMN PLUS 1 PIC X(3) VALUE "XYZ"
               PRESENT WHEN W-ONE = "N".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R-1.
           GENERATE DT.
           IF FUNCTION EXCEPTION-STATUS = SPACES
               DISPLAY "NONE AT THE WIDTH"
           ELSE
               DISPLAY "RAISED AT THE WIDTH"
           END-IF.
           MOVE "N" TO W-ONE.
           GENERATE DT.
           IF FUNCTION EXCEPTION-STATUS = "EC-REPORT-PAGE-WIDTH"
               DISPLAY "RAISED PAST THE WIDTH"
           ELSE
               DISPLAY "NONE PAST THE WIDTH"
           END-IF.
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
