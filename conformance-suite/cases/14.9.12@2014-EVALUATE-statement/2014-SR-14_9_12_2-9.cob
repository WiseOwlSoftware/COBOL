      *>--- conformance-case
      *> id: 2014-SR-14_9_12_2-9
      *> rules: [2014-SR-14.9.12.2-9, SR-14.9.13.3-9, SR-8.5.1.12.1-p2]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: 2014-SR-14_9_12_2-9-ok
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:14.9.13.3 SR9 (§2014:14.9.12.2 SR9): neither identifier-3
      *> nor identifier-4 shall reference a variable-length group. S, V
      *> and F are compatible groups, so their comparison is permitted.
      *> identifier-3 is V, the variable-length one. The control makes
      *> its table of fixed capacity. Fails if the marked line is
      *> accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S51G1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S.
          05 SA PIC X(3) VALUE "BBB".
          05 SB PIC X OCCURS 2 VALUE "B".
       01 V.
          05 VA PIC X(3) VALUE "AAA".
          05 VB PIC X OCCURS DYNAMIC.
       01 F.
          05 FA PIC X(3) VALUE "ZZZ".
          05 FB PIC X OCCURS 2 VALUE "Z".
       PROCEDURE DIVISION.
       MAIN.
<<         EVALUATE S WHEN V THRU F DISPLAY "IN"
             WHEN OTHER DISPLAY "OUT"
           END-EVALUATE
           STOP RUN.
