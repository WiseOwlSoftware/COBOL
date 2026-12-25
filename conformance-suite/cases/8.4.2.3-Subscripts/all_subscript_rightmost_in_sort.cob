      *>--- conformance-case
      *> id: all_subscript_rightmost_in_sort
      *> rules: [SR-8.4.2.3.3-6, 2014-SR-8.4.1.2.2-6,
      *>    2002-SR-8.4.1.2.2-5, SR-8.4.2.3.3-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.4.2.3.3 SR6, §2014:8.4.1.2.2 SR6, §2002:8.4.1.2.2
      *> SR5: ALL is the rightmost subscript of the table of the SORT
      *> statement. The table is E2 of the first R2, whose elements 2,
      *> 1 and 3 become 3, 2 and 1; the second R2 keeps 546.
      *> Fails if the statement is refused, or sorts other elements.
      *> The control of all-subscript-left-of-the-rightmost-in-sort.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTALLC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T2 VALUE "213546".
           05  R2 OCCURS 2.
               10  E2 PIC 9 OCCURS 3.
       PROCEDURE DIVISION.
       MAIN-P.
           SORT E2(1, ALL) DESCENDING KEY E2
           DISPLAY T2
           STOP RUN.
