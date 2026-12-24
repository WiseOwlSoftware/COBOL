      *>--- conformance-case
      *> id: all-subscript-left-of-the-rightmost-in-sort
      *> rules: [SR-8.4.2.3.3-6, 2014-SR-8.4.1.2.2-6,
      *>    2002-SR-8.4.1.2.2-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: all_subscript_rightmost_in_sort
      *> source-format: fixed
      *>---
      *> §2023:8.4.2.3.3 SR6, §2014:8.4.1.2.2 SR6: outside a function
      *> argument the subscript ALL may be used only "as the rightmost
      *> or only subscript of a table in the table format of a SORT
      *> statement."
      *> §2002:8.4.1.2.2 SR5: "In a SORT statement that references a
      *> table, subscripting may be specified with the rightmost
      *> subscript being the word ALL."
      *> The marked statement writes it as the left one of two
      *> subscripts.
      *> Fails if ALL is taken at any place among the subscripts.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTALLF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T2 VALUE "213546".
           05  R2 OCCURS 2.
               10  E2 PIC 9 OCCURS 3.
       PROCEDURE DIVISION.
       MAIN-P.
<<         SORT E2(ALL, 1) DESCENDING KEY E2
           DISPLAY T2
           STOP RUN.
