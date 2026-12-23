      *>--- conformance-case
      *> id: 2014-SR-13_18_38_2-4-occ-sr4-strong-ok
      *> rules: [2014-SR-13.18.38.2-4]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.38.2 SR4: the accepted form. The program must
      *> translate and run at 2014 and print the lines of its .out.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCCSR4STRONGOK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TR TYPEDEF STRONG.
          05 T OCCURS 3 ASCENDING KEY K INDEXED BY IX.
             10 G.
                15 K PIC X.
       01 R TYPE TR.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "OK".
           STOP RUN.
