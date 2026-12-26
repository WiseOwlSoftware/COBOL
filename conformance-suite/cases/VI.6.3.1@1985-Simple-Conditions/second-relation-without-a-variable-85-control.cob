      *>--- conformance-case
      *> id: second-relation-without-a-variable-85-control
      *> rules: [1985-SR-VI.6.3.1.1-p3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of second-relation-without-a-variable-85: both
      *> relations refer to N, whose value 1 makes both true.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1006RVC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           IF N = 1 AND 2 > N DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
