      *>--- conformance-case
      *> id: pb236-add-giving-alphanumeric-ok
      *> rules: [2002-SR-14.8.2.2-4, 2014-SR-14.9.2.2-4, SR-14.9.2.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb236-add-giving-alphanumeric:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB236ADDGIVX-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X-ALPHA PIC 9(5).
       PROCEDURE DIVISION.
       MAIN.
           ADD 1 2 GIVING X-ALPHA.
           STOP RUN.
