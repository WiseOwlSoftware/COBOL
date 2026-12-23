      *>--- conformance-case
      *> id: 2014-SR-13_18_38_2-1-level66-control
      *> rules: [2014-SR-13.18.38.2-1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.38.2 SR1: the accepted form. The program must
      *> translate and run at 2014 and print the lines of its .out.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R33L66C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 A PIC X.
          05 B PIC X.
       66 R RENAMES A THRU B.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "OK".
           STOP RUN.
