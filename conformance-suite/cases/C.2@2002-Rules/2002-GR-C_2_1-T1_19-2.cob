      *>--- conformance-case
      *> id: 2002-GR-C_2_1-T1_19-2
      *> rules: [2002-GR-C.2.1-T1.19, 2014-GR-B.3.1-T1.41]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:C.2.1 Table 1 row 19 (?). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GEORG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XႠY PIC 9 VALUE 0.
       01 XჅY PIC 9 VALUE 1.
       01 XაY PIC 9 VALUE 2.
       01 XჶY PIC 9 VALUE 3.
       PROCEDURE DIVISION.
           DISPLAY XႠY.
           DISPLAY XჅY.
           DISPLAY XაY.
           DISPLAY XჶY.
           STOP RUN.
