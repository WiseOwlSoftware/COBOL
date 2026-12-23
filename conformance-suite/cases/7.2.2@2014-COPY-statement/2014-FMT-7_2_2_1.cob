      *>--- conformance-case
      *> id: 2014-FMT-7_2_2_1
      *> rules: [2014-FMT-7.2.2.1]
      *> accept: [2014]
      *> files: [PWLIB.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.2.2.1 (COPY statement). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r37 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPMX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY PWLIB REPLACING ==OLD-X== BY AAA
           "two" BY =="six"==
           X-OLD BY ==BBB==.
       PROCEDURE DIVISION.
           DISPLAY AAA.
           DISPLAY BBB.
           STOP RUN.
