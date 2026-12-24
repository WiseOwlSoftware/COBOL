      *>--- conformance-case
      *> id: printable_size_by_page_width
      *> rules: [GR-13.18.14.4-3, 2002-GR-13.16.14.3-3,
      *>    2014-GR-13.18.14.3-3]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:13.18.14.3 GR3: "The printable-size of a printable item
      *> is the number of columns required for printing the characters
      *> described by the item's PICTURE clause or, in the absence of a
      *> PICTURE clause, the literal specified in the VALUE clause.
      *> There is a one-to-one correspondence between a column and a
      *> character in an alphanumeric character set."
      *> The records of a report file are the implementor's, so nothing
      *> is read back. §2014:13.18.14.3 GR5 lets the program see where
      *> a line ends: a line whose last column passes the page width
      *> sets EC-REPORT-PAGE-WIDTH, and one that ends in the last
      *> column does not. The items B and C end every line, and
      *> together they end in the last column (the lines that fit) or
      *> one past it. Every item of the relative set that ends a line
      *> has its own PRESENT WHEN clause, all of them true, and each
      *> alone fits, which is what §2014:13.18.14.2 SR8c asks.
      *> The width is 20. Z,ZZ9.99- describes 9 characters, whatever
      *> value is printed, and leaves 11 columns. "ABCDE" without a
      *> PICTURE has 5 and leaves 15. The two together have 14 and
      *> leave 6. Fails if the size is that of the printed value or of
      *> the sending item.
       >>TURN EC-REPORT-PAGE-WIDTH CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLSIZE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "colsize.txt".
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
       01  W-N    PIC S9(4)V99 VALUE 7.
       REPORT SECTION.
       RD  R-1 PAGE LIMIT IS 60 LINES 20 COLUMNS.
       01  DE-1 TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC Z,ZZ9.99- SOURCE W-N.
           03  COLUMN PLUS 1 PIC X(5) VALUE ALL "B"
               PRESENT WHEN W-YES = "Y".
           03  COLUMN PLUS 1 PIC X(6) VALUE ALL "C"
               PRESENT WHEN W-AND = "Y".
       01  DE-2 TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC Z,ZZ9.99- SOURCE W-N.
           03  COLUMN PLUS 1 PIC X(6) VALUE ALL "B"
               PRESENT WHEN W-YES = "Y".
           03  COLUMN PLUS 1 PIC X(6) VALUE ALL "C"
               PRESENT WHEN W-AND = "Y".
       01  DE-3 TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 VALUE "ABCDE".
           03  COLUMN PLUS 1 PIC X(7) VALUE ALL "B"
               PRESENT WHEN W-YES = "Y".
           03  COLUMN PLUS 1 PIC X(8) VALUE ALL "C"
               PRESENT WHEN W-AND = "Y".
       01  DE-4 TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 VALUE "ABCDE".
           03  COLUMN PLUS 1 PIC X(8) VALUE ALL "B"
               PRESENT WHEN W-YES = "Y".
           03  COLUMN PLUS 1 PIC X(8) VALUE ALL "C"
               PRESENT WHEN W-AND = "Y".
       01  DE-5 TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC Z,ZZ9.99- SOURCE W-N.
           03  COLUMN PLUS 1 VALUE "ABCDE"
               PRESENT WHEN W-P1 = "Y".
           03  COLUMN PLUS 1 PIC X(3) VALUE ALL "B"
               PRESENT WHEN W-YES = "Y".
           03  COLUMN PLUS 1 PIC X(3) VALUE ALL "C"
               PRESENT WHEN W-AND = "Y".
       01  DE-6 TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC Z,ZZ9.99- SOURCE W-N.
           03  COLUMN PLUS 1 VALUE "ABCDE"
               PRESENT WHEN W-P1 = "Y".
           03  COLUMN PLUS 1 PIC X(3) VALUE ALL "B"
               PRESENT WHEN W-YES = "Y".
           03  COLUMN PLUS 1 PIC X(4) VALUE ALL "C"
               PRESENT WHEN W-AND = "Y".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R-1
           MOVE "PICTURE FITS" TO W-NAME
           GENERATE DE-1
           PERFORM SHOW-P
           MOVE "PICTURE PASSES" TO W-NAME
           GENERATE DE-2
           PERFORM SHOW-P
           MOVE "LITERAL FITS" TO W-NAME
           GENERATE DE-3
           PERFORM SHOW-P
           MOVE "LITERAL PASSES" TO W-NAME
           GENERATE DE-4
           PERFORM SHOW-P
           MOVE "BOTH FIT" TO W-NAME
           GENERATE DE-5
           PERFORM SHOW-P
           MOVE "BOTH PASS" TO W-NAME
           GENERATE DE-6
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
