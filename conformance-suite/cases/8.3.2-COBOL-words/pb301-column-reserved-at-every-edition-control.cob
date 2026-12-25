      *>--- conformance-case
      *> id: pb301-column-reserved-at-every-edition-control
      *> rules: [SR-8.3.2.1-1, SR-8.3.2.4.1-p1, 2014-SR-8.9-T1,
      *>    2002-SR-8.9-T1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of pb301-column-reserved-at-every-edition:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB301COLUMNRES.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 COLUMN-A PIC X(3) VALUE "W22".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "DONE".
           STOP RUN.
