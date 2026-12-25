      *>--- conformance-case
      *> id: evaluate-variable-length-group-against-elementary-item-ok
      *> rules: [SR-8.5.1.12.1-p2, 2014-GR-8.5.1.9-p2, SR-14.9.13.3-7,
      *>    2014-SR-14.9.12.2-7]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> The control of
      *> evaluate-variable-length-group-against-elementary-item: the
      *> selection object F1 is a group that is compatible with G1
      *> (§2023:8.5.1.12.1, §2014:8.5.1.9) and holds the same characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVVGC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  A1 PIC X(2) VALUE "AB".
           05  T1 PIC X OCCURS DYNAMIC CAPACITY IN C1 FROM 1.
       01  F1.
           05  A2 PIC X(2) VALUE "AB".
           05  T2 PIC X OCCURS 3.
       01  X1 PIC X(5) VALUE "ABCDE".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "C" TO T1 (1) T2 (1)
           MOVE "D" TO T1 (2) T2 (2)
           MOVE "E" TO T1 (3) T2 (3)
             EVALUATE G1 WHEN F1 DISPLAY "EQUAL"
             WHEN OTHER DISPLAY "UNEQUAL"
           END-EVALUATE
           DISPLAY X1
           STOP RUN.
