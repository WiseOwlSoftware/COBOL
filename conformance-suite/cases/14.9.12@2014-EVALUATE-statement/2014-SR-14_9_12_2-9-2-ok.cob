      *>--- conformance-case
      *> id: 2014-SR-14_9_12_2-9-2-ok
      *> rules: [2014-SR-14.9.12.2-9, SR-14.9.13.3-9]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-14_9_12_2-9-2:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S51G2-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(3) VALUE "BBB".
       01 V.
          05 VA PIC X(3) VALUE "AAA".
          05 VD PIC X VALUE "A".
       01 F PIC X(3) VALUE "ZZZ".
       01 T.
          05 TE PIC X OCCURS DYNAMIC.
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE S WHEN F THRU V DISPLAY "IN"
             WHEN OTHER DISPLAY "OUT"
           END-EVALUATE
           STOP RUN.
