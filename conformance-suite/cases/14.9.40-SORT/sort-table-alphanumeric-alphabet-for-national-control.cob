      *>--- conformance-case
      *> id: sort-table-alphanumeric-alphabet-for-national-control
      *> rules: [SR-14.9.40.3-2, 2014-SR-14.9.36.2-3,
      *>    2002-SR-14.8.36.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of sort-table-alphanumeric-alphabet-for-national:
      *> N-NAT defines a national collating sequence, C before B before
      *> A, and the table is sorted by it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTNFA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A-AN IS "CBA"
           ALPHABET N-NAT FOR NATIONAL IS N"CBA".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 3 TIMES.
             10 K PIC N.
             10 V PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE N"A" TO K (1)
           MOVE "1" TO V (1)
           MOVE N"C" TO K (2)
           MOVE "3" TO V (2)
           MOVE N"B" TO K (3)
           MOVE "2" TO V (3)
           SORT E ASCENDING KEY K SEQUENCE FOR NATIONAL IS N-NAT
           DISPLAY V (1) V (2) V (3)
           STOP RUN.
