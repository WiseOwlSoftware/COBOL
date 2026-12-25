      *>--- conformance-case
      *> id: set-index-to-negative-85-control
      *> rules: [1985-SR-VI.6.23.3-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> Control of set-index-to-negative-85: integer-1 is positive, and
      *> written with a sign.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETTON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E PIC X OCCURS 9 INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX TO +1
           DISPLAY "DONE".
           STOP RUN.
