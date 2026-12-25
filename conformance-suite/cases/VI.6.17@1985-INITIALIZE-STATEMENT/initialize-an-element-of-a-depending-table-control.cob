      *>--- conformance-case
      *> id: initialize-an-element-of-a-depending-table-control
      *> rules: [1985-SR-VI.6.17.3-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of initialize-an-element-of-a-depending-table: the
      *> same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITOELC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  G.
           05  T PIC X OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "AB" TO G.
           INITIALIZE T (1).
           DISPLAY T (1) T (2).
           STOP RUN.
