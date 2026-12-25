      *>--- conformance-case
      *> id: subscript-on-condition-name-of-no-table-control
      *> rules: [SR-8.4.2.3.3-2, 2014-SR-8.4.1.2.2-2,
      *>    2002-SR-8.4.1.2.2-2, 1985-SR-IV.4.3.8.2.3-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of subscript-on-condition-name-of-no-table: the
      *> condition-name has no subscript.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBCNDNT-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S1 PIC 9 VALUE 1.
           88  S1-ONE VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF S1-ONE DISPLAY "ONE".
           STOP RUN.
