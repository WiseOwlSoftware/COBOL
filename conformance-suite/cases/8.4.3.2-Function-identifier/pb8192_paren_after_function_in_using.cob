      *>--- conformance-case
      *> id: pb8192_paren_after_function_in_using
      *> rules: [2002-SR-8.4.2.2.2-4, 2014-SR-8.4.2.2.2-6, SR-8.4.3.2.3-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8192.
      *> The arguments of a CALL to a program with a prototype are a
      *> list too: TWO and (A + 1) are two arguments.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDER IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC 99.
       01 Y PIC 99.
       PROCEDURE DIVISION USING X Y.
       END PROGRAM ADDER.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. TWO.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 99.
       PROCEDURE DIVISION RETURNING R.
       MAIN-P.
           MOVE 2 TO R
           GOBACK.
       END FUNCTION TWO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION TWO
           PROGRAM ADDER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 99 VALUE 9.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL ADDER USING BY CONTENT FUNCTION TWO (A + 1)
           CALL ADDER USING TWO (A * 2)
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 99.
       LINKAGE SECTION.
       01 X PIC 99.
       01 Y PIC 99.
       PROCEDURE DIVISION USING X Y.
       MAIN-P.
           COMPUTE N = X * 10 + Y
           DISPLAY X " " Y " " N
           GOBACK.
       END PROGRAM ADDER.
