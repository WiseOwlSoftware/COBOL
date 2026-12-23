      *>--- conformance-case
      *> id: 2014-SR-13_18_38_2-9-dynamic-table-control
      *> rules: [2014-SR-13.18.38.2-9]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.38.2 SR9: the accepted form. The program must
      *> translate and run at 2014 and print the lines of its .out.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R33K9C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 T OCCURS 3 ASCENDING KEY G INDEXED BY IX.
             10 G.
                15 F PIC X.
             10 E OCCURS DYNAMIC CAPACITY IN C.
                15 X PIC X.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "OK".
           STOP RUN.
