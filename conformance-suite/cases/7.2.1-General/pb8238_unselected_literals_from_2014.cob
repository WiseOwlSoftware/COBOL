      *>--- conformance-case
      *> id: pb8238_unselected_literals_from_2014
      *> rules: [SR-7.2.1-p2, 2014-SR-7.2-p2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> files: [PB8238N.cpy]
      *> portable: unverified
      *>---
      *> The control of the pb8238 refusals: from 2014 a
      *> literal may have no character between its delimiters
      *> (§2014:8.3.1.2; §2023:8.3.3.2.4 GR3), so each of them
      *> is syntactically correct in the initial source text
      *> (§2014:7.2; §2023:7.2.1), in the false path of an IF
      *> directive and where a REPLACE statement takes it away.
      *> The MOVE statement moves "A", the text the REPLACE
      *> statement gives.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8238G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
       >>IF 1 = 2
           MOVE "" TO A.
           DISPLAY ''.
           DISPLAY X"" N"" NX"" B"" BX"".
           COPY PB8238N REPLACING =="Z"== BY ==""==.
       >>END-IF
           REPLACE ==""== BY =="A"==.
           MOVE "" TO A.
           REPLACE OFF.
           DISPLAY A.
           DISPLAY "OK".
           STOP RUN.
