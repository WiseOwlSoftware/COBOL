      *>--- conformance-case
      *> id: constant-byte-length-data-name-subscript-ok
      *> rules: [2014-SR-13.10.2-3, SR-13.10.3-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of constant-byte-length-data-name-subscript:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONBLSUB-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  I PIC 9 VALUE 2.
       01  T.
           05  E PIC X(3) OCCURS 4.
       01  K CONSTANT AS BYTE-LENGTH OF E (2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
