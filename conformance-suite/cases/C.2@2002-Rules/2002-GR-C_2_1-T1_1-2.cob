      *>--- conformance-case
      *> id: 2002-GR-C_2_1-T1_1-2
      *> rules: [2002-GR-C.2.1-T1.1, 2014-GR-B.3.1-T1.1]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:C.2.1 Table 1 row 1 (?). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2002 w4 by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LATIN1D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X-À PIC X(2) VALUE "AG".
       01 Xä-Y PIC X(2) VALUE "AE".
       01 Xÿ PIC X(2) VALUE "YU".
       PROCEDURE DIVISION.
           DISPLAY X-À
           DISPLAY Xä-Y
           DISPLAY Xÿ
           STOP RUN.
