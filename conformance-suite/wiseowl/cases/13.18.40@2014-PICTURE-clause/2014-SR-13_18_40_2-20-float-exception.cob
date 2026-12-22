      *>--- conformance-case
      *> id: 2014-SR-13_18_40_2-20-float-exception
      *> rules: [2014-SR-13.18.40.2-20]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.40.2 SR20: the accepted form. The program must
      *> translate and run at 2014 and print the lines of its .out.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLT20.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC -9.9E+99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE -1500 TO A.
           DISPLAY "[" A "]".
           STOP RUN.
