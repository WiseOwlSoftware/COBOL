      *>--- conformance-case
      *> id: 2014-GR-7_2_2_3-7
      *> rules: [2014-GR-7.2.2.3-7]
      *> accept: [2014]
      *> files: [G7LIB.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.2.2.3 GR7 (COPY statement). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r5 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G7U.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AAA PIC X(3) VALUE "old".
       01 BBB PIC X(3) VALUE "new".
       PROCEDURE DIVISION.
       MAIN-P.
           COPY G7LIB REPLACING ==AAA== BY ==BBB==.
           COPY G7LIB.
           DISPLAY "END".
           STOP RUN.
