      *>--- conformance-case
      *> id: column_alignment_by_page_width
      *> rules: [GR-13.18.14.4-6, 2002-GR-13.16.14.3-6,
      *>    2014-GR-13.18.14.3-6, 2002-SR-13.16.14.2-8,
      *>    2014-SR-13.18.14.2-8, SR-13.18.14.3-8]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:13.18.14.3 GR6: integer-1 is the leftmost column of a
      *> LEFT item, the rightmost of a RIGHT item, the center column of
      *> a CENTER item of odd size, and of one of even size the column
      *> left of the middle.
      *> The records of a report file are the implementor's, so nothing
      *> is read back. §2014:13.18.14.3 GR5 lets the program see where
      *> a line ends: a line whose last column passes the page width
      *> sets EC-REPORT-PAGE-WIDTH, and one that ends in the last
      *> column does not. The items B and C end every line, and
      *> together they end in the last column (the lines that fit) or
      *> one past it. Every item of the relative set that ends a line
      *> has its own PRESENT WHEN clause, all of them true, and each
      *> alone fits, which is what §2014:13.18.14.2 SR8c asks.
      *> The width is 12. LEFT 3 of X(4) is 3-6 and leaves 6 columns;
      *> so does COLUMN 3, for which LEFT is assumed (§2014:13.18.14.2
      *> SR9). RIGHT 7 of X(4) is 4-7 and leaves 5. CENTER 5 of X(3) is
      *> 4-6 and leaves 6; of X(4) it is 4-7 and leaves 5. Fails if an
      *> item is put one column off.
       >>TURN EC-REPORT-PAGE-WIDTH CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLALIGN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "colalign.txt".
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
           03  COLUMN 1 PIC X(2) VALUE "PP".
           03  COLUMN LEFT 3 PIC X(4) VALUE "AAAA".
           03  COLUMN PLUS 1 PIC X(3) VALUE ALL "B"
               PRESENT WHEN W-YES = "Y".
           03  COLUMN PLUS 1 PIC X(3) VALUE ALL "C"
               PRESENT WHEN W-AND = "Y".
       01  DE-2 TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC X(2) VALUE "PP".
           03  COLUMN LEFT 3 PIC X(4) VALUE "AAAA".
           03  COLUMN PLUS 1 PIC X(4) VALUE ALL "B"
               PRESENT WHEN W-YES = "Y".
           03  COLUMN PLUS 1 PIC X(3) VALUE ALL "C"
               PRESENT WHEN W-AND = "Y".
       01  DE-3 TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC X(2) VALUE "PP".
           03  COLUMN 3 PIC X(4) VALUE "AAAA".
           03  COLUMN PLUS 1 PIC X(3) VALUE ALL "B"
               PRESENT WHEN W-YES = "Y".
           03  COLUMN PLUS 1 PIC X(3) VALUE ALL "C"
               PRESENT WHEN W-AND = "Y".
       01  DE-4 TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC X(2) VALUE "PP".
           03  COLUMN 3 PIC X(4) VALUE "AAAA".
           03  COLUMN PLUS 1 PIC X(4) VALUE ALL "B"
               PRESENT WHEN W-YES = "Y".
           03  COLUMN PLUS 1 PIC X(3) VALUE ALL "C"
               PRESENT WHEN W-AND = "Y".
       01  DE-5 TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC X(3) VALUE "PPP".
           03  COLUMN RIGHT 7 PIC X(4) VALUE "AAAA".
           03  COLUMN PLUS 1 PIC X(2) VALUE ALL "B"
               PRESENT WHEN W-YES = "Y".
           03  COLUMN PLUS 1 PIC X(3) VALUE ALL "C"
               PRESENT WHEN W-AND = "Y".
       01  DE-6 TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC X(3) VALUE "PPP".
           03  COLUMN RIGHT 7 PIC X(4) VALUE "AAAA".
           03  COLUMN PLUS 1 PIC X(3) VALUE ALL "B"
               PRESENT WHEN W-YES = "Y".
           03  COLUMN PLUS 1 PIC X(3) VALUE ALL "C"
               PRESENT WHEN W-AND = "Y".
       01  DE-7 TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC X(3) VALUE "PPP".
           03  COLUMN CENTER 5 PIC X(3) VALUE "AAA".
           03  COLUMN PLUS 1 PIC X(3) VALUE ALL "B"
               PRESENT WHEN W-YES = "Y".
           03  COLUMN PLUS 1 PIC X(3) VALUE ALL "C"
               PRESENT WHEN W-AND = "Y".
       01  DE-8 TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC X(3) VALUE "PPP".
           03  COLUMN CENTER 5 PIC X(3) VALUE "AAA".
           03  COLUMN PLUS 1 PIC X(4) VALUE ALL "B"
               PRESENT WHEN W-YES = "Y".
           03  COLUMN PLUS 1 PIC X(3) VALUE ALL "C"
               PRESENT WHEN W-AND = "Y".
       01  DE-9 TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC X(3) VALUE "PPP".
           03  COLUMN CENTER 5 PIC X(4) VALUE "AAAA".
           03  COLUMN PLUS 1 PIC X(2) VALUE ALL "B"
               PRESENT WHEN W-YES = "Y".
           03  COLUMN PLUS 1 PIC X(3) VALUE ALL "C"
               PRESENT WHEN W-AND = "Y".
       01  DE-10 TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC X(3) VALUE "PPP".
           03  COLUMN CENTER 5 PIC X(4) VALUE "AAAA".
           03  COLUMN PLUS 1 PIC X(3) VALUE ALL "B"
               PRESENT WHEN W-YES = "Y".
           03  COLUMN PLUS 1 PIC X(3) VALUE ALL "C"
               PRESENT WHEN W-AND = "Y".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R-1
           MOVE "LEFT FITS" TO W-NAME
           GENERATE DE-1
           PERFORM SHOW-P
           MOVE "LEFT PASSES" TO W-NAME
           GENERATE DE-2
           PERFORM SHOW-P
           MOVE "NEITHER FITS" TO W-NAME
           GENERATE DE-3
           PERFORM SHOW-P
           MOVE "NEITHER PASSES" TO W-NAME
           GENERATE DE-4
           PERFORM SHOW-P
           MOVE "RIGHT FITS" TO W-NAME
           GENERATE DE-5
           PERFORM SHOW-P
           MOVE "RIGHT PASSES" TO W-NAME
           GENERATE DE-6
           PERFORM SHOW-P
           MOVE "ODD FITS" TO W-NAME
           GENERATE DE-7
           PERFORM SHOW-P
           MOVE "ODD PASSES" TO W-NAME
           GENERATE DE-8
           PERFORM SHOW-P
           MOVE "EVEN FITS" TO W-NAME
           GENERATE DE-9
           PERFORM SHOW-P
           MOVE "EVEN PASSES" TO W-NAME
           GENERATE DE-10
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
