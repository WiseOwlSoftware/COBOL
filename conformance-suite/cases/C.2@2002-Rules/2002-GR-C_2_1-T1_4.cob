      *>--- conformance-case
      *> id: 2002-GR-C_2_1-T1_4
      *> rules: [2002-GR-C.2.1-T1.4, 2014-GR-B.3.1-T1.4]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:C.2.1 Table 1 row 4 (?). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ARMTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ԱԲԳ PIC X(2) VALUE "OK".
       01 մնշ PIC X(2) VALUE "AB".
       PROCEDURE DIVISION.
           DISPLAY ԱԲԳ.
           DISPLAY մնշ.
           STOP RUN.
