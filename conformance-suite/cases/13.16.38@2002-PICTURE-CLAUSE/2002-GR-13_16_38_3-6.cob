      *>--- conformance-case
      *> id: 2002-GR-13_16_38_3-6
      *> rules: [2002-GR-13.16.38.3-6, 2014-GR-13.18.40.3-6]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:13.16.38.3 GR6 (§2014:13.18.40.3 GR6): an alphanumeric
      *> item has a combination of the symbols A, X and 9 with "at least
      *> one symbol 'X'", or with "at least two different symbols from
      *> this set". A9 has no X and is alphanumeric by the second: it
      *> takes ABC as AB, and the integer 7, which no alphabetic item
      *> may receive, as a 7 and a space. X9 is alphanumeric by the
      *> first.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICALNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A9 PIC A9.
       01 W-X9 PIC X9.
       PROCEDURE DIVISION.
           MOVE "ABC" TO W-A9
           MOVE "7" TO W-X9
           DISPLAY "[" W-A9 "]"
           MOVE 7 TO W-A9
           DISPLAY "[" W-A9 "]"
           DISPLAY "[" W-X9 "]"
           STOP RUN.
