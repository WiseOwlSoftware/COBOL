      *>--- conformance-case
      *> id: 2002-SR-8_4_2_2_2-8-control
      *> rules: [2002-SR-8.4.2.2.2-8, 2014-SR-8.4.2.2.2-10,
      *>    SR-8.4.3.2.3-10]
      *> accept: {from: 2002}
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> The control of
      *> 2002-SR-8_4_2_2_2-8:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. TWICE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC S9(4) BINARY.
       01 R PIC S9(4) BINARY.
       PROCEDURE DIVISION USING BY VALUE N RETURNING R.
           COMPUTE R = N * 2.
       END FUNCTION TWICE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION TWICE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC S9(4) BINARY VALUE 21.
       01 B PIC S9(4) BINARY VALUE 21.
       01 D PIC 9(4).
       PROCEDURE DIVISION.
           MOVE FUNCTION TWICE(A) TO D.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM MAINP-C.
