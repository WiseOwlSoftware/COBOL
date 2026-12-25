      *>--- conformance-case
      *> id: report_item_clauses_as_in_data_description
      *> rules: [GR-13.15.4-2, 2002-GR-13.13.3-2, 2014-GR-13.15.3-2,
      *>    2014-FMT-13.15.1]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:13.15.3 GR2: in a report group description entry the
      *> USAGE, PICTURE, BLANK WHEN ZERO and JUSTIFIED clauses, among
      *> others, are the clauses of the data description entry and obey
      *> their rules.
      *> The records of a report file are the implementor's, so nothing
      *> is read back. §2014:13.18.14.3 GR5 lets the program see where
      *> a line ends: a line whose last column passes the page width
      *> sets EC-REPORT-PAGE-WIDTH, and one that ends in the last
      *> column does not. The items B and C end every line, and
      *> together they end in the last column (the lines that fit) or
      *> one past it. Every item of the relative set that ends a line
      *> has its own PRESENT WHEN clause, all of them true, and each
      *> alone fits, which is what §2014:13.18.14.2 SR8c asks.
      *> The width is 20. The symbol V is not counted in the size of an
      *> item, so 9(3)V99 has 5 columns, and BLANK WHEN ZERO makes the
      *> item spaces without changing its size: 15 are left. X(4)
      *> JUSTIFIED RIGHT has 4 columns whatever the size of its source:
      *> 11 are left. Fails if a clause is refused in a report item or
      *> gives it another size than a data item has.
       >>TURN EC-REPORT-PAGE-WIDTH CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPTCLAUS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "rptclaus.txt".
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
       01  W-Z    PIC 9(2) VALUE 0.
       01  W-J    PIC X VALUE "J".
       REPORT SECTION.
       RD  R-1 PAGE LIMIT IS 60 LINES 20 COLUMNS.
       01  DE-1 TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC 9(3)V99 USAGE IS DISPLAY
               BLANK WHEN ZERO SOURCE W-Z.
           03  COLUMN PLUS 1 PIC X(7) VALUE ALL "B"
               PRESENT WHEN W-YES = "Y".
           03  COLUMN PLUS 1 PIC X(8) VALUE ALL "C"
               PRESENT WHEN W-AND = "Y".
       01  DE-2 TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC 9(3)V99 USAGE IS DISPLAY
               BLANK WHEN ZERO SOURCE W-Z.
           03  COLUMN PLUS 1 PIC X(8) VALUE ALL "B"
               PRESENT WHEN W-YES = "Y".
           03  COLUMN PLUS 1 PIC X(8) VALUE ALL "C"
               PRESENT WHEN W-AND = "Y".
       01  DE-3 TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC 9(3)V99 USAGE IS DISPLAY
               BLANK WHEN ZERO SOURCE W-Z.
           03  COLUMN PLUS 1 PIC X(4) JUSTIFIED RIGHT SOURCE W-J
               PRESENT WHEN W-P1 = "Y".
           03  COLUMN PLUS 1 PIC X(5) VALUE ALL "B"
               PRESENT WHEN W-YES = "Y".
           03  COLUMN PLUS 1 PIC X(6) VALUE ALL "C"
               PRESENT WHEN W-AND = "Y".
       01  DE-4 TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC 9(3)V99 USAGE IS DISPLAY
               BLANK WHEN ZERO SOURCE W-Z.
           03  COLUMN PLUS 1 PIC X(4) JUSTIFIED RIGHT SOURCE W-J
               PRESENT WHEN W-P1 = "Y".
           03  COLUMN PLUS 1 PIC X(6) VALUE ALL "B"
               PRESENT WHEN W-YES = "Y".
           03  COLUMN PLUS 1 PIC X(6) VALUE ALL "C"
               PRESENT WHEN W-AND = "Y".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R-1
           MOVE "ZERO FITS" TO W-NAME
           GENERATE DE-1
           PERFORM SHOW-P
           MOVE "ZERO PASSES" TO W-NAME
           GENERATE DE-2
           PERFORM SHOW-P
           MOVE "JUSTIFIED FITS" TO W-NAME
           GENERATE DE-3
           PERFORM SHOW-P
           MOVE "JUSTIFIED PASSES" TO W-NAME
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
