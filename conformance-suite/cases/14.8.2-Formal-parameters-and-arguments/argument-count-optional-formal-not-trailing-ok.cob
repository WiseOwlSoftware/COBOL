      *>--- conformance-case
      *> id: argument-count-optional-formal-not-trailing-ok
      *> rules: [2002-SR-14.7.1-p1, 2014-SR-14.8.1-p1, SR-14.8.2.1-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of argument-count-optional-formal-not-trailing:
      *> the same program with an argument for each formal parameter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ARGOPT-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
           CALL "ARGOPTS" AS NESTED USING A A
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ARGOPTS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC X(3).
       01 Y PIC X(3).
       PROCEDURE DIVISION USING OPTIONAL X Y.
           DISPLAY "CALLED".
       END PROGRAM ARGOPTS.
       END PROGRAM ARGOPT-C.
