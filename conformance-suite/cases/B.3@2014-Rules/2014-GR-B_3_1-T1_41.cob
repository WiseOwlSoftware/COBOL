      *>--- conformance-case
      *> id: 2014-GR-B_3_1-T1_41
      *> rules: [2014-GR-B.3.1-T1.41]
      *> accept: [2014]
      *> requires: [2014-A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:B.3.1 Table 1 row 41 (?). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r35 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. B31R41.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ႠA PIC X VALUE "1".
       01 BႲC PIC X VALUE "2".
       01 DჅ PIC X VALUE "3".
       01 აE PIC X VALUE "4".
       01 FუG PIC X VALUE "5".
       01 Hჶ PIC X VALUE "6".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY ႠA BႲC DჅ აE FუG Hჶ
           STOP RUN.
