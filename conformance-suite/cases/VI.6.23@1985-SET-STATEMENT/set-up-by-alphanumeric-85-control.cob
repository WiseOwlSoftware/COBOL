      *>--- conformance-case
      *> id: set-up-by-alphanumeric-85-control
      *> rules: [1985-SR-VI.6.23.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> Control of set-up-by-alphanumeric-85: identifier-3 is an
      *> elementary numeric integer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETUPAN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E PIC X OCCURS 9 INDEXED BY IX.
       01  N PIC 99 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX TO 2
           SET IX DOWN BY N
           DISPLAY "DONE".
           STOP RUN.
