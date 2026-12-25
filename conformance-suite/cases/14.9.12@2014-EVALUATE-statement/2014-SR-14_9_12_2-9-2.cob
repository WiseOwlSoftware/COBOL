      *>--- conformance-case
      *> id: 2014-SR-14_9_12_2-9-2
      *> rules: [2014-SR-14.9.12.2-9, SR-14.9.13.3-9]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: 2014-SR-14_9_12_2-9-2-ok
      *> requires: [A.4.4, A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:14.9.13.3 (§2014:14.9.12.2, §2002:14.8.12.2) SR9: neither
      *> identifier-3 nor identifier-4 shall reference a variable-length
      *> group. identifier-4 is one. The control makes the group of
      *> fixed length. Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S51G2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(3) VALUE "BBB".
       01 V.
          05 VA PIC X(3) VALUE "AAA".
          05 VD PIC X DYNAMIC LENGTH.
       01 F PIC X(3) VALUE "ZZZ".
       01 T.
          05 TE PIC X OCCURS DYNAMIC.
       PROCEDURE DIVISION.
       MAIN.
<<         EVALUATE S WHEN F THRU V DISPLAY "IN"
             WHEN OTHER DISPLAY "OUT"
           END-EVALUATE
           STOP RUN.
