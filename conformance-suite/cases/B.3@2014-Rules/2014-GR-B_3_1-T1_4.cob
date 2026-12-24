      *>--- conformance-case
      *> id: 2014-GR-B_3_1-T1_4
      *> rules: [2014-GR-B.3.1-T1.4]
      *> accept: [2014]
      *> requires: [2014-A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:B.3.1 Table 1 row 4 (?). An output test: the program must
      *> translate and run at 2014 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2014 r35 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. B31R4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ԱA PIC X VALUE "1".
       01 BՃC PIC X VALUE "2".
       01 DՖ PIC X VALUE "3".
       01 աE PIC X VALUE "4".
       01 FմG PIC X VALUE "5".
       01 Hև PIC X VALUE "6".
       01 և PIC X VALUE "7".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY ԱA BՃC DՖ աE FմG Hև և
           STOP RUN.
