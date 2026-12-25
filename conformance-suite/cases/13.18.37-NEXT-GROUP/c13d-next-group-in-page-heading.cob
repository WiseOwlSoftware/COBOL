      *>--- conformance-case
      *> id: c13d-next-group-in-page-heading
      *> rules: [SR-13.18.37.3-4, 2014-SR-13.18.37.2-4,
      *>     2002-SR-13.16.35.2-4, 1985-SR-XIII.3.16.3-5,
      *>     1985-GR-XIII.3.10.2-p2]
      *> flag: {kind: syntax, at: {from: 85},
      *>    why: "the entry's TYPE and NEXT GROUP clauses show it: the
      *>    table of the page heading lists no combination with a NEXT
      *>    GROUP clause"}
      *> control: c13d-next-group-in-page-heading-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.37.3 SR4: the NEXT GROUP clause shall not be
      *> specified in a page heading.
      *> §1985:XIII.3.10.2: "Columns 1 and 2 of a presentation rules
      *> table list all of the permissible combinations of LINE NUMBER
      *> and NEXT GROUP clauses for the designated report group type".
      *> The page heading's table, Table 2, has no NEXT GROUP clause in
      *> column 2 of any row.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D495.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13d495.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 30 LINES FIRST DETAIL 5 FOOTING 20.
       01  H TYPE PH
<<         NEXT GROUP PLUS 1.
           02  LINE 1 COLUMN 1 PIC X VALUE "H".
       01  DET TYPE DE.
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
