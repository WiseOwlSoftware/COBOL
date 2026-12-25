      *>--- conformance-case
      *> id: set-up-by-index-data-item-85-control
      *> rules: [1985-SR-VI.6.23.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of set-up-by-index-data-item-85: identifier-3 is an
      *> elementary numeric integer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETUPXC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E PIC X OCCURS 9 INDEXED BY IX.
       01  XD USAGE IS INDEX.
       01  N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX TO 1.
           SET XD TO IX.
           SET IX UP BY N.
           DISPLAY "DONE".
           STOP RUN.
