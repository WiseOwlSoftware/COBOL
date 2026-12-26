      *>--- conformance-case
      *> id: redefines_sort_file_records_implicitly
      *> rules: [SR-13.18.44.3-3, 2014-SR-13.18.44.2-3,
      *>    2002-SR-13.16.42.2-3, 1985-SR-VI.5.10.3-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_18_44_2-3: the two records of the
      *> sort-merge file have no REDEFINES clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M10SDC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "s.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD S.
       01 SR PIC X(4).
       01 SR2 PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
