      *>--- conformance-case
      *> id: relation_of_two_compatible_variable_length_groups
      *> rules: [SR-8.5.1.12.1-p2, GR-8.5.1.12.1-p1, GR-8.8.4.2.1-p6,
      *>    GR-8.8.4.2.1-13, 2014-SR-8.8.4.1.1-12, 2014-GR-8.5.1.9-p2]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:8.5.1.12.1 p2 (§2014:8.5.1.9): a variable-length group
      *> "may not undergo a comparison or a move operation, in either
      *> direction, explicitly or otherwise, unless the other operand
      *> is a compatible group".
      *> G1 and G2 are compatible and hold the same characters. The
      *> control of the refusal of a relation with an elementary item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VGR0.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  A1 PIC X(2) VALUE "AB".
           05  D1 PIC X DYNAMIC LENGTH VALUE "CDE".
       01  G2.
           05  A2 PIC X(2) VALUE "AB".
           05  D2 PIC X DYNAMIC LENGTH VALUE "CDE".
       01  X1 PIC X(5) VALUE "ABCDE".
       PROCEDURE DIVISION.
       MAIN-P.
           IF G1 = G2
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "UNEQUAL"
           END-IF
           DISPLAY X1
           STOP RUN.
