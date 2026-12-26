      *>--- conformance-case
      *> id: assumed_page_width_of_a_printed_line
      *> rules: [GR-13.18.39.4-5, 2014-GR-13.18.39.3-5,
      *>    2002-GR-13.16.37.3-5]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.3-46, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.39.4 GR5 (§2014:13.18.39.3 GR5, §2002:13.16.37.3
      *> GR5): "If integer-2 is omitted, a value of 999 is assumed for
      *> the page width." The PAGE clause gives no columns. The line
      *> has an item in columns 200 to 202 and one in columns 997 to
      *> 999, so it ends at the page width: EC-REPORT-PAGE-WIDTH is not
      *> raised and the whole line is printed. The file is read back a
      *> character at a time, and each character of the line that is
      *> not a space is shown with its column.
      *> Fails if a line is printed with another width, such as 132:
      *> the exception condition exists, or the items are cut off.
       >>TURN EC-REPORT-PAGE-WIDTH CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PGW999.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PGW999.TXT".
           SELECT CHK ASSIGN TO "PGW999.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  W-END  PIC X VALUE "N".
       01  W-COL  PIC 9(4) VALUE 0.
       01  W-SHOW PIC ZZZ9.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES.
       01  D1 TYPE DETAIL LINE PLUS 1.
           03  COLUMN 200 PIC X(3) VALUE "ABC".
           03  COLUMN 997 PIC X(3) VALUE "XYZ".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R1
           GENERATE D1
           IF FUNCTION EXCEPTION-STATUS = SPACES
               DISPLAY "NO EXCEPTION"
           ELSE
               DISPLAY FUNCTION EXCEPTION-STATUS
           END-IF
           TERMINATE R1
           CLOSE PRT
           OPEN INPUT CHK
           PERFORM UNTIL W-END = "Y"
               READ CHK
                   AT END MOVE "Y" TO W-END
                   NOT AT END PERFORM TAKE-P
               END-READ
           END-PERFORM
           CLOSE CHK
           STOP RUN.
       TAKE-P.
           IF CHK-REC = SYM-X0A OR SYM-X0C OR SYM-X0D
               MOVE 0 TO W-COL
           ELSE
               ADD 1 TO W-COL
               IF CHK-REC NOT = SPACE
                   MOVE W-COL TO W-SHOW
                   DISPLAY CHK-REC " IN COLUMN " W-SHOW
               END-IF
           END-IF.
