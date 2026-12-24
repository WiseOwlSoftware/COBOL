      *>--- conformance-case
      *> id: horizontal_counter_by_page_width
      *> rules: [GR-13.18.14.4-9, 2002-GR-13.16.14.3-9,
      *>    2014-GR-13.18.14.3-9]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:13.18.14.3 GR9: "The rightmost column position of each
      *> printable item becomes the new value of the horizontal
      *> counter."
      *> The records of a report file are the implementor's, so nothing
      *> is read back. §2014:13.18.14.3 GR5 lets the program see where
      *> a line ends: a line whose last column passes the page width
      *> sets EC-REPORT-PAGE-WIDTH, and one that ends in the last
      *> column does not. The items B and C end every line, and
      *> together they end in the last column (the lines that fit) or
      *> one past it. Every item of the relative set that ends a line
      *> has its own PRESENT WHEN clause, all of them true, and each
      *> alone fits, which is what §2014:13.18.14.2 SR8c asks.
      *> The width is 12. AA is the first item, so PLUS 2 is its
      *> leftmost column: 2-3. DD starts at 3 + 3 = 6: 6-7. In the
      *> ABSOLUTE lines E is in column 9, after which 3 columns are
      *> left; in the RELATIVE lines 5 are left after DD. Fails if an
      *> item, relative or absolute, does not move the counter, or
      *> moves it to its leftmost column.
       >>TURN EC-REPORT-PAGE-WIDTH CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLCOUNT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "colcount.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  W-YES  PIC X VALUE "Y".
       01  W-AND  PIC X VALUE "Y".
       01  W-P1   PIC X VALUE "Y".
       01  W-P2   PIC X VALUE "Y".
       01  W-NAME PIC X(16).
       01  W-EC   PIC X(31).
       REPORT SECTION.
       RD  R-1 PAGE LIMIT IS 60 LINES 12 COLUMNS.
       01  DE-1 TYPE DETAIL LINE PLUS 1.
           03  COLUMN PLUS 2 PIC X(2) VALUE "AA".
           03  COLUMN PLUS 3 PIC X(2) VALUE "DD".
           03  COLUMN 9 PIC X VALUE "E".
           03  COLUMN PLUS 1 PIC X(1) VALUE ALL "B"
               PRESENT WHEN W-YES = "Y".
           03  COLUMN PLUS 1 PIC X(2) VALUE ALL "C"
               PRESENT WHEN W-AND = "Y".
       01  DE-2 TYPE DETAIL LINE PLUS 1.
           03  COLUMN PLUS 2 PIC X(2) VALUE "AA".
           03  COLUMN PLUS 3 PIC X(2) VALUE "DD".
           03  COLUMN 9 PIC X VALUE "E".
           03  COLUMN PLUS 1 PIC X(2) VALUE ALL "B"
               PRESENT WHEN W-YES = "Y".
           03  COLUMN PLUS 1 PIC X(2) VALUE ALL "C"
               PRESENT WHEN W-AND = "Y".
       01  DE-3 TYPE DETAIL LINE PLUS 1.
           03  COLUMN PLUS 2 PIC X(2) VALUE "AA"
               PRESENT WHEN W-P1 = "Y".
           03  COLUMN PLUS 3 PIC X(2) VALUE "DD"
               PRESENT WHEN W-P2 = "Y".
           03  COLUMN PLUS 1 PIC X(2) VALUE ALL "B"
               PRESENT WHEN W-YES = "Y".
           03  COLUMN PLUS 1 PIC X(3) VALUE ALL "C"
               PRESENT WHEN W-AND = "Y".
       01  DE-4 TYPE DETAIL LINE PLUS 1.
           03  COLUMN PLUS 2 PIC X(2) VALUE "AA"
               PRESENT WHEN W-P1 = "Y".
           03  COLUMN PLUS 3 PIC X(2) VALUE "DD"
               PRESENT WHEN W-P2 = "Y".
           03  COLUMN PLUS 1 PIC X(3) VALUE ALL "B"
               PRESENT WHEN W-YES = "Y".
           03  COLUMN PLUS 1 PIC X(3) VALUE ALL "C"
               PRESENT WHEN W-AND = "Y".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R-1
           MOVE "ABSOLUTE FITS" TO W-NAME
           GENERATE DE-1
           PERFORM SHOW-P
           MOVE "ABSOLUTE PASSES" TO W-NAME
           GENERATE DE-2
           PERFORM SHOW-P
           MOVE "RELATIVE FITS" TO W-NAME
           GENERATE DE-3
           PERFORM SHOW-P
           MOVE "RELATIVE PASSES" TO W-NAME
           GENERATE DE-4
           PERFORM SHOW-P
           TERMINATE R-1
           CLOSE PRT
           STOP RUN.
       SHOW-P.
           MOVE FUNCTION EXCEPTION-STATUS TO W-EC
           IF W-EC = SPACES
               MOVE "NONE" TO W-EC
           END-IF
           DISPLAY W-NAME " " W-EC
           SET LAST EXCEPTION TO OFF.
