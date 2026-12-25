      *>--- conformance-case
      *> id: type-detail-above-its-limit-below-two-or-page-headings
      *> rules: [GR-13.18.57.4-7, 2014-GR-13.18.57.3-7,
      *>    2002-GR-13.16.55.3-7]
      *> flag: {kind: syntax, at: {from: 2002}, why: "a syntax rule
      *>     of the LINE clause forbids a line above the upper limit,
      *>     and the integers of the report description give it"}
      *> control: type-detail-at-its-limit-below-two-or-page-headings
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.57.4 GR7 d) 3 (§2014:13.18.57.3 GR7,
      *> §2002:13.16.55.3 GR7): the upper limit of a detail is the line
      *> following the last line of the lowest-level control heading
      *> with an OR PAGE phrase. The heading of J is printed on line 2,
      *> FIRST DETAIL, and that of K, the lower level, on line 3, so the
      *> limit is line 4. The detail has line 3. A compiler that takes
      *> the heading of the higher level has the limit 3 and accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYDETA2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "TYDETA2.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  J PIC 9 VALUE 1.
       01  K PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 CONTROLS ARE J K PAGE LIMIT IS 8 LINES
           HEADING 1 FIRST DETAIL 2.
       01  TYPE CONTROL HEADING J OR PAGE LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "J".
       01  TYPE CONTROL HEADING K OR PAGE LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "K".
<<     01  D1 TYPE DETAIL LINE 3.
           03 COLUMN 1 PIC X VALUE "D".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
