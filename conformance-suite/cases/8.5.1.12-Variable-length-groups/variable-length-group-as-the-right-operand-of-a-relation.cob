      *>--- conformance-case
      *> id: variable-length-group-as-the-right-operand-of-a-relation
      *> rules: [SR-8.5.1.12.1-p2, 2014-GR-8.5.1.9-p2]
      *> flag: {kind: syntax, at: {from: 2014}, why: "The operands of
      *>    the relation are in the source text"}
      *> control: relation_of_two_compatible_variable_length_groups
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:8.5.1.12.1: a variable-length group "may not undergo a
      *> comparison or a move operation, in either direction,
      *> explicitly or otherwise, unless the other operand is a
      *> compatible group". The group G1 is the right operand and X1 is
      *> an elementary item.
      *> A compiler that looks at the left operand alone fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VGR2.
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
<<         IF X1 = G1
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "UNEQUAL"
           END-IF
           DISPLAY X1
           STOP RUN.
