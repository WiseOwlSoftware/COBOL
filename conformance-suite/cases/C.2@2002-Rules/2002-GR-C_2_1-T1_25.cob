      *>--- conformance-case
      *> id: 2002-GR-C_2_1-T1_25
      *> rules: [2002-GR-C.2.1-T1.25, 2014-GR-B.3.1-T1.57]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:C.2.1 Table 1 row 25 (?). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIGITS2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ITEM-٣ PIC X(2) VALUE "AB".
       01 ITEM-٤ PIC X(2) VALUE "CD".
       PROCEDURE DIVISION.
           DISPLAY ITEM-٣.
           DISPLAY ITEM-٤.
           STOP RUN.
