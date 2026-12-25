      *>--- conformance-case
      *> id: evaluate-variable-length-group-against-elementary-item
      *> rules: [SR-8.5.1.12.1-p2, 2014-GR-8.5.1.9-p2, SR-14.9.13.3-7,
      *>    2014-SR-14.9.12.2-7]
      *> flag: {kind: syntax, at: {from: 2014}, why: "The operands of
      *>    the comparison are in the source text"}
      *> control: evaluate-variable-length-group-against-elementary-item-ok
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:8.5.1.12.1 p2 (§2014:8.5.1.9): a variable-length group "may
      *> not undergo a comparison or a move operation, in either
      *> direction, explicitly or otherwise, unless the other operand is a
      *> compatible group" (2014: "cannot undergo").
      *> The comparison is the one that EVALUATE makes: what stands in a
      *> selection object "shall be valid operands for comparison to the
      *> corresponding operand in the set of selection subjects"
      *> (§2023:14.9.13.3 SR7a, §2014:14.9.12.2 SR7a). The selection
      *> subject G1 is a variable-length group and X1 an elementary item
      *> of the same characters. In the control the selection object is a
      *> compatible group.
      *> Fails if the compatibility is checked in relation conditions
      *> alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVVGR.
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
<<           EVALUATE G1 WHEN X1 DISPLAY "EQUAL"
             WHEN OTHER DISPLAY "UNEQUAL"
           END-EVALUATE
           DISPLAY X1
           STOP RUN.
