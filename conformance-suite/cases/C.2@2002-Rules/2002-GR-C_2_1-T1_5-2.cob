      *>--- conformance-case
      *> id: 2002-GR-C_2_1-T1_5-2
      *> rules: [2002-GR-C.2.1-T1.5, 2014-GR-B.3.1-T1.5,
      *>    2014-GR-B.3.1-T1.6]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:C.2.1 Table 1 row 5 (?). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2002 w4 by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HEBTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-אבת PIC X(4) VALUE "ALEF".
       01 X-װײ PIC X(3) VALUE "YID".
       01 XבְY PIC X(3) VALUE "BET".
       PROCEDURE DIVISION.
           DISPLAY WS-אבת
           DISPLAY X-װײ
           DISPLAY XבְY
           STOP RUN.
