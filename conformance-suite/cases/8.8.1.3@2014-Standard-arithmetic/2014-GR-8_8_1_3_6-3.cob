      *>--- conformance-case
      *> id: 2014-GR-8_8_1_3_6-3
      *> rules: [2014-GR-8.8.1.3.6-3]
      *> accept: [2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.8.1.3.6 GR3 (Standard arithmetic). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r7 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SGNEG.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 3.
       01 N PIC S9 VALUE -3.
       PROCEDURE DIVISION.
      *> 1 / (A ** 3) is 1 / 27. The product of three thirds, each
      *> truncated to 32 digits, differs at the 31st digit.
           IF A ** N = 1 / (A * A * A) DISPLAY "RECIP EQ"
           ELSE DISPLAY "RECIP NE" END-IF
           IF A ** N = (1 / A) * (1 / A) * (1 / A)
               DISPLAY "THIRDS EQ" ELSE DISPLAY "THIRDS NE" END-IF
           STOP RUN.
