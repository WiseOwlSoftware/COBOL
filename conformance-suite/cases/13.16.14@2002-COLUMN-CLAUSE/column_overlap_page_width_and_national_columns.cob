      *>--- conformance-case
      *> id: column_overlap_page_width_and_national_columns
      *> rules: [2002-GR-13.16.14.3-2, 2002-GR-13.16.14.3-4,
      *>    2002-GR-13.16.14.3-5]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:13.16.14.3: a violation of the rules for a printed
      *> line sets an exception condition, which the program checks
      *> and a declarative shows. Items under different PRESENT
      *> WHEN clauses make each program line legal
      *> (§2002:13.16.14.2 SR8).
      *> GR4, line D1: AAA at 1-3 and BBB at 2-4. With only one of
      *> them present no column is used twice, though BBB adjoins C
      *> at 5: nothing is raised. With both, EC-REPORT-COLUMN-
      *> OVERLAP is.
      *> GR5, line D2: a page of 20 columns; 12 and 8 characters
      *> fill it and raise nothing; 12 and 9 exceed it and raise
      *> EC-REPORT-PAGE-WIDTH, and the line is printed all the
      *> same: LINE-COUNTER goes on by one. That the line is cut at
      *> column 20 shows on the printed page only.
      *> GR2: the number of columns of a national character is the
      *> implementor's, but it is fixed. D3 has 2 national
      *> characters and 15 others, D4 has 4 and 10: each exceeds 20
      *> columns when a national character takes more than two and
      *> a half, and not otherwise, so the exception is raised for
      *> both or for neither: SAME.
      *> Fails if an absent item is counted, a full line is taken
      *> for an excess, or the national characters have no fixed
      *> number of columns.
       >>TURN EC-REPORT-COLUMN-OVERLAP CHECKING ON
       >>TURN EC-REPORT-PAGE-WIDTH CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLEXC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P ASSIGN TO "COLEXC.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  P REPORT IS R.
       WORKING-STORAGE SECTION.
       01  W1 PIC 9 VALUE 1.
       01  W2 PIC 9 VALUE 0.
       01  W3 PIC 9 VALUE 0.
       01  QUIET PIC 9 VALUE 0.
       01  L PIC 99.
       01  N PIC 9 VALUE 0.
       01  N3 PIC 9.
       REPORT SECTION.
       RD  R PAGE LIMIT IS 60 LINES 20 COLUMNS.
       01  D1 TYPE DETAIL.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC X(3) VALUE "AAA" PRESENT WHEN W1 = 1.
               10  COLUMN 2 PIC X(3) VALUE "BBB" PRESENT WHEN W2 = 1.
               10  COLUMN 5 PIC X VALUE "C".
       01  D2 TYPE DETAIL.
           05  LINE PLUS 1.
               10  COLUMN PLUS 1 PIC X(12) VALUE ALL "A"
                   PRESENT WHEN W1 = 1.
               10  COLUMN PLUS 1 PIC X(8) VALUE ALL "B"
                   PRESENT WHEN W2 = 1.
               10  COLUMN PLUS 1 PIC X(9) VALUE ALL "C"
                   PRESENT WHEN W3 = 1.
       01  D3 TYPE DETAIL.
           05  LINE PLUS 1.
               10  COLUMN PLUS 1 PIC N(2) VALUE N"AA"
                   PRESENT WHEN W1 = 1.
               10  COLUMN PLUS 1 PIC X(15) VALUE ALL "X"
                   PRESENT WHEN W2 = 1.
       01  D4 TYPE DETAIL.
           05  LINE PLUS 1.
               10  COLUMN PLUS 1 PIC N(4) VALUE N"AAAA"
                   PRESENT WHEN W1 = 1.
               10  COLUMN PLUS 1 PIC X(10) VALUE ALL "X"
                   PRESENT WHEN W2 = 1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       EXC-SECT SECTION.
           USE AFTER EXCEPTION CONDITION EC-REPORT-COLUMN-OVERLAP
               EC-REPORT-PAGE-WIDTH.
       EXC-PARA.
           ADD 1 TO N
           IF QUIET = 0
               DISPLAY FUNCTION EXCEPTION-STATUS
           END-IF.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           OPEN OUTPUT P
           INITIATE R
           DISPLAY "ONLY A"
           GENERATE D1
           MOVE 0 TO W1
           MOVE 1 TO W2
           DISPLAY "ONLY B"
           GENERATE D1
           MOVE 1 TO W1
           DISPLAY "12 AND 8"
           GENERATE D2
           MOVE 0 TO W2
           MOVE 1 TO W3
           DISPLAY "12 AND 9"
           MOVE LINE-COUNTER TO L
           GENERATE D2
           IF LINE-COUNTER = L + 1
               DISPLAY "LINE PRINTED"
           ELSE
               DISPLAY "WRONG: LINE PRINTED"
           END-IF
           MOVE 1 TO QUIET W2
           MOVE 0 TO N
           GENERATE D3
           MOVE N TO N3
           MOVE 0 TO N
           GENERATE D4
           IF N = N3
               DISPLAY "SAME"
           ELSE
               DISPLAY "WRONG: DIFFERENT"
           END-IF
           MOVE 0 TO QUIET
           DISPLAY "A AND B"
           GENERATE D1
           TERMINATE R
           CLOSE P
           STOP RUN.
