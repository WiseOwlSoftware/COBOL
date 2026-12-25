      *>--- conformance-case
      *> id: pb382-class-as-data-name-at-85-control
      *> rules: [1985-SR-IV.4.2.2.1-1, 1985-SR-IV.4.2.2.1.3-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb382-class-as-data-name-at-85: the same
      *> program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB382C-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OK1 PIC X.
       01 KLASS PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
