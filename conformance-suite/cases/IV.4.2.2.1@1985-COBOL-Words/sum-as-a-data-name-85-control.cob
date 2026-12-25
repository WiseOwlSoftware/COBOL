      *>--- conformance-case
      *> id: sum-as-a-data-name-85-control
      *> rules: [1985-SR-IV.4.2.2.1-2, 1985-SR-IV.4.2.2.1.4-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of sum-as-a-data-name-85: the same program with
      *> the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMNAM-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TOTAL-1 PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
