      *>--- conformance-case
      *> id: second-subscript-that-is-alphanumeric-85-control
      *> rules: [1985-SR-IV.4.3.8.2.3-5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of second-subscript-that-is-alphanumeric-85: the
      *> same program without the violation. N is 2 and M is 1: the
      *> first element of the second row.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBSEC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T VALUE "PQRS".
           05  R OCCURS 2 TIMES.
               10  E PIC X OCCURS 2 TIMES.
       01  S PIC X VALUE "1".
       01  N PIC 9 VALUE 2.
       01  M PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY E (N, M).
           STOP RUN.
