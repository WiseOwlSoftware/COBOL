      *>--- conformance-case
      *> id: initialize-group-deeper-depending-table-control
      *> rules: [1985-SR-VI.6.17.3-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of initialize-group-deeper-depending-table: T has
      *> a fixed number of occurrences. The five characters of G become
      *> spaces.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INIODODC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 3.
       01  G.
           05  A PIC X.
           05  H.
               10  B PIC X.
               10  T PIC X OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABCDE" TO G.
           INITIALIZE G.
           DISPLAY "(" G ")".
           STOP RUN.
