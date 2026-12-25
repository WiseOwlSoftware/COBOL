      *>--- conformance-case
      *> id: source_statement_before_each_line
      *> rules: [GR-13.18.53.4-1, GR-13.18.53.4-2, GR-13.18.53.4-3,
      *>    2002-GR-13.16.51.3-1, 2002-GR-13.16.51.3-2,
      *>    2002-GR-13.16.51.3-3, 2014-GR-13.18.53.3-1,
      *>    2014-GR-13.18.53.3-2, 2014-GR-13.18.53.3-3, FMT-13.18.53.2]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.3-46, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.53.4 GR3: "a MOVE or COMPUTE statement is
      *> implicitly executed before the associated report line is
      *> printed": the MOVE of GR1 for an identifier without ROUNDED,
      *> otherwise the COMPUTE of GR2, rounded if the clause is. An
      *> entry with no COLUMN clause that no SUM clause refers to
      *> "causes no action".
      *> The line is printed twice, each time with other values. The
      *> program reads the print file back and shows each line that is
      *> not blank, without the characters that end a line or a page.
      *>            A   A / 4 ROUNDED   A / 4   D ROUNDED   D
      *>   10 2.46  10  2.5: 3          2       2.5         2.4
      *>   14 3.88  14  3.5: 4          3       3.9         3.8
      *> D-NONE has no COLUMN clause. Its operand divides by zero: the
      *> statement would raise EC-SIZE-ZERO-DIVIDE, whose checking is
      *> on, if it were executed.
      *> §2014:13.18.53.3 and §2002:13.16.51.3 GR1 to GR3 are the same.
      *> Fails if a value is taken before the line it is printed on, if
      *> ROUNDED has no effect or is taken where it is not written, or
      *> if the unprintable item is computed.
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCSTMT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "SRCSTMT.TXT".
           SELECT CHK ASSIGN TO "SRCSTMT.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  W-A    PIC 99.
       01  W-D    PIC 9V99.
       01  W-Z    PIC 9 VALUE 0.
       01  WS-EOF PIC X VALUE "N".
       01  WS-I   PIC 99 VALUE 0.
       01  WS-LINE PIC X(16) VALUE SPACES.
       REPORT SECTION.
       RD  R-1 PAGE LIMIT IS 10 LINES.
       01  DT TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC 99 SOURCE W-A.
           03  COLUMN 4 PIC 9 SOURCE W-A / 4 ROUNDED.
           03  COLUMN 6 PIC 9 SOURCE W-A / 4.
           03  COLUMN 8 PIC 9.9 SOURCE W-D ROUNDED.
           03  COLUMN 12 PIC 9.9 SOURCE W-D.
           03  D-NONE PIC 9 SOURCE W-A / W-Z.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R-1.
           MOVE 10 TO W-A.
           MOVE 2.46 TO W-D.
           GENERATE DT.
           MOVE 14 TO W-A.
           MOVE 3.88 TO W-D.
           GENERATE DT.
           IF FUNCTION EXCEPTION-STATUS = SPACES
               DISPLAY "NO ACTION FOR THE UNPRINTABLE ITEM"
           ELSE
               DISPLAY "THE UNPRINTABLE ITEM WAS COMPUTED"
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
                   IF WS-I NOT > 16
                       MOVE CHK-REC TO WS-LINE (WS-I:1)
                   END-IF
           END-EVALUATE.
       SHOW-LINE.
           IF WS-LINE NOT = SPACES
               DISPLAY "[" WS-LINE "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
