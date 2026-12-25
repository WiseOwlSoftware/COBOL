      *>--- conformance-case
      *> id: national_columns_fixed_correspondence
      *> rules: [GR-13.18.14.4-2, SR-13.18.60.3-7,
      *>    2002-GR-13.16.14.3-2, 2014-GR-13.18.14.3-2,
      *>    2014-SR-13.18.60.2-7, 2002-SR-13.16.58.2-6]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:13.18.14.3 GR2: "There is a fixed correspondence,
      *> specified by the implementor, between a column and a character
      *> in a national character set." How many columns a national
      *> character takes is the implementor's; that the number is the
      *> same for every character and every item is not, and that is
      *> what the program asks. It fills each line with alphanumeric
      *> items of one column a character until the line passes the page
      *> width of 40 (EC-REPORT-PAGE-WIDTH, GR5) and keeps the filling:
      *> the columns the national item takes are 41 less it. Two items
      *> of two characters with different contents take the same
      *> columns, and an item of four characters takes twice as many.
      *> The filling is built of items of 1, 2, 4, 8, 16 and 16
      *> columns, each with its own PRESENT WHEN clause
      *> (§2014:13.18.14.2 SR8c).
      *> §2014:13.18.60.2 SR7: "Only the DISPLAY or NATIONAL phrase may
      *> be specified in any USAGE clause associated with a report
      *> group item." Both are.
       >>TURN EC-REPORT-PAGE-WIDTH CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATCOLS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "natcols.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  W-N1   PIC N(2) VALUE N"AB".
       01  W-N2   PIC N(2) VALUE N"9 ".
       01  W-N4   PIC N(4) VALUE N"WXYZ".
       01  W-BITS.
           05  W-BIT PIC 9 OCCURS 6 TIMES.
       01  W-WHICH PIC 9.
       01  W-FILL PIC 99.
       01  W-LEFT PIC 99.
       01  W-USED.
           05  W-COLS PIC 99 OCCURS 3 TIMES.
       01  W-FOUND PIC X.
       REPORT SECTION.
       RD  R-1 PAGE LIMIT IS 60 LINES 40 COLUMNS.
       01  DE-1 TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC N(2) USAGE IS NATIONAL SOURCE W-N1.
           03  COLUMN PLUS 1 PIC X(1) USAGE IS DISPLAY
               VALUE ALL "*" PRESENT WHEN W-BIT (1) = 1.
           03  COLUMN PLUS 1 PIC X(2) USAGE IS DISPLAY
               VALUE ALL "*" PRESENT WHEN W-BIT (2) = 1.
           03  COLUMN PLUS 1 PIC X(4) USAGE IS DISPLAY
               VALUE ALL "*" PRESENT WHEN W-BIT (3) = 1.
           03  COLUMN PLUS 1 PIC X(8) USAGE IS DISPLAY
               VALUE ALL "*" PRESENT WHEN W-BIT (4) = 1.
           03  COLUMN PLUS 1 PIC X(16) USAGE IS DISPLAY
               VALUE ALL "*" PRESENT WHEN W-BIT (5) = 1.
           03  COLUMN PLUS 1 PIC X(16) USAGE IS DISPLAY
               VALUE ALL "*" PRESENT WHEN W-BIT (6) = 1.
       01  DE-2 TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC N(2) USAGE IS NATIONAL SOURCE W-N2.
           03  COLUMN PLUS 1 PIC X(1) USAGE IS DISPLAY
               VALUE ALL "*" PRESENT WHEN W-BIT (1) = 1.
           03  COLUMN PLUS 1 PIC X(2) USAGE IS DISPLAY
               VALUE ALL "*" PRESENT WHEN W-BIT (2) = 1.
           03  COLUMN PLUS 1 PIC X(4) USAGE IS DISPLAY
               VALUE ALL "*" PRESENT WHEN W-BIT (3) = 1.
           03  COLUMN PLUS 1 PIC X(8) USAGE IS DISPLAY
               VALUE ALL "*" PRESENT WHEN W-BIT (4) = 1.
           03  COLUMN PLUS 1 PIC X(16) USAGE IS DISPLAY
               VALUE ALL "*" PRESENT WHEN W-BIT (5) = 1.
           03  COLUMN PLUS 1 PIC X(16) USAGE IS DISPLAY
               VALUE ALL "*" PRESENT WHEN W-BIT (6) = 1.
       01  DE-3 TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC N(4) USAGE IS NATIONAL SOURCE W-N4.
           03  COLUMN PLUS 1 PIC X(1) USAGE IS DISPLAY
               VALUE ALL "*" PRESENT WHEN W-BIT (1) = 1.
           03  COLUMN PLUS 1 PIC X(2) USAGE IS DISPLAY
               VALUE ALL "*" PRESENT WHEN W-BIT (2) = 1.
           03  COLUMN PLUS 1 PIC X(4) USAGE IS DISPLAY
               VALUE ALL "*" PRESENT WHEN W-BIT (3) = 1.
           03  COLUMN PLUS 1 PIC X(8) USAGE IS DISPLAY
               VALUE ALL "*" PRESENT WHEN W-BIT (4) = 1.
           03  COLUMN PLUS 1 PIC X(16) USAGE IS DISPLAY
               VALUE ALL "*" PRESENT WHEN W-BIT (5) = 1.
           03  COLUMN PLUS 1 PIC X(16) USAGE IS DISPLAY
               VALUE ALL "*" PRESENT WHEN W-BIT (6) = 1.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R-1
           PERFORM VARYING W-WHICH FROM 1 BY 1 UNTIL W-WHICH > 3
               PERFORM MEASURE-P
           END-PERFORM
           TERMINATE R-1
           CLOSE PRT
           IF W-COLS (1) = W-COLS (2)
               DISPLAY "SAME FOR EVERY CONTENT"
           ELSE
               DISPLAY "CONTENT CHANGES THE COLUMNS"
           END-IF
           IF W-COLS (3) = W-COLS (1) + W-COLS (2)
               DISPLAY "TWICE THE CHARACTERS, TWICE THE COLUMNS"
           ELSE
               DISPLAY "NOT IN PROPORTION"
           END-IF
           STOP RUN.
       MEASURE-P.
           MOVE "N" TO W-FOUND
           PERFORM VARYING W-FILL FROM 1 BY 1
                   UNTIL W-FILL > 47 OR W-FOUND = "Y"
               PERFORM SET-BITS-P
               SET LAST EXCEPTION TO OFF
               EVALUATE W-WHICH
                   WHEN 1 GENERATE DE-1
                   WHEN 2 GENERATE DE-2
                   WHEN 3 GENERATE DE-3
               END-EVALUATE
               IF FUNCTION EXCEPTION-STATUS NOT = SPACES
                   MOVE "Y" TO W-FOUND
                   COMPUTE W-COLS (W-WHICH) = 41 - W-FILL
               END-IF
           END-PERFORM
           IF W-FOUND = "N"
               DISPLAY "THE WIDTH WAS NOT REACHED"
               MOVE 0 TO W-COLS (W-WHICH)
           END-IF.
       SET-BITS-P.
           MOVE ZEROS TO W-BITS
           MOVE W-FILL TO W-LEFT
           IF W-LEFT > 31
               MOVE 1 TO W-BIT (6)
               SUBTRACT 16 FROM W-LEFT
           END-IF
           IF W-LEFT > 15
               MOVE 1 TO W-BIT (5)
               SUBTRACT 16 FROM W-LEFT
           END-IF
           IF W-LEFT > 7
               MOVE 1 TO W-BIT (4)
               SUBTRACT 8 FROM W-LEFT
           END-IF
           IF W-LEFT > 3
               MOVE 1 TO W-BIT (3)
               SUBTRACT 4 FROM W-LEFT
           END-IF
           IF W-LEFT > 1
               MOVE 1 TO W-BIT (2)
               SUBTRACT 2 FROM W-LEFT
           END-IF
           MOVE W-LEFT TO W-BIT (1).
