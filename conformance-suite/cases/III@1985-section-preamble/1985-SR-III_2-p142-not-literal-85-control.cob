      *>--- conformance-case
      *> id: 1985-SR-III_2-p142-not-literal-85-control
      *> rules: [1985-SR-III.2-p142]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-III_2-p142-not-literal-85: integer-2 is the
      *> literal 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCCLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  Y PIC 9 VALUE 3.
       01  T.
<<         05  E PIC X OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABC" TO T.
           DISPLAY E (Y) E (1).
           STOP RUN.
