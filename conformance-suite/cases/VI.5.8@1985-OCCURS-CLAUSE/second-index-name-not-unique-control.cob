      *>--- conformance-case
      *> id: second-index-name-not-unique-control
      *> rules: [1985-SR-VI.5.8.3-14]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of second-index-name-not-unique: the data item is
      *> IZ, and both index-names are unique.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IXNSECC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  IZ PIC 9.
       01  TAB.
           05  ELT PIC X OCCURS 3 TIMES INDEXED BY IX IY.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
