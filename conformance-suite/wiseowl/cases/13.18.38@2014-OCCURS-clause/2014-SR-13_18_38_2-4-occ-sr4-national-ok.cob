      *>--- conformance-case
      *> id: 2014-SR-13_18_38_2-4-occ-sr4-national-ok
      *> rules: [2014-SR-13.18.38.2-4]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.38.2 SR4: the accepted form. The program must
      *> translate and run at 2014 and print the lines of its .out.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCCSR4NATIONALOK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 T OCCURS 3 ASCENDING KEY K INDEXED BY IX.
             10 G GROUP-USAGE NATIONAL.
                15 K PIC N(2).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "OK".
           STOP RUN.
