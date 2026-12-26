      *>--- conformance-case
      *> id: screen_from_subscripted_table_element
      *> rules: [2002-SR-8.4.1.2.2-5, 2014-SR-8.4.1.2.2-5,
      *>    SR-8.4.2.3.3-5]
      *> accept: {from: 2002}
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> The control of screen-from-table-element-without-occurs: TE has
      *> a subscript in the FROM clause. The screen is not displayed.
      *> Fails if a subscript is refused in a FROM clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCRFTEC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TB.
           05  TE PIC X(3) OCCURS 3 TIMES.
       SCREEN SECTION.
       01  S1.
           05  LINE 1 COLUMN 1 PIC X(3) FROM TE (2).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "ACCEPTED"
           STOP RUN.
