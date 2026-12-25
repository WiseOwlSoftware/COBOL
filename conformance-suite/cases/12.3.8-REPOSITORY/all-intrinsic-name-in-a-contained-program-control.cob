      *>--- conformance-case
      *> id: all-intrinsic-name-in-a-contained-program-control
      *> rules: [SR-12.3.8.3-13, 2014-SR-12.3.7.2-13,
      *>    2002-SR-12.2.7.2-13]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of all-intrinsic-name-in-a-contained-program:
      *> MAX-1 is the name of no function.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. AINCK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ALL INTRINSIC.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "AINCKS"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. AINCKS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MAX-1 PIC X.
       PROCEDURE DIVISION.
       SUB-P.
           DISPLAY "CONTAINED"
           EXIT PROGRAM.
       END PROGRAM AINCKS.
       END PROGRAM AINCK.
