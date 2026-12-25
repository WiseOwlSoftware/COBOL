      *>--- conformance-case
      *> id: strong14_corresponding_of_a_variable_length_group
      *> rules: [GR-14.7.6-p1, 2014-GR-14.7.5-p1]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:14.7.6 p1 (§2014:14.7.5 p1): "D1 and D2 are identifiers
      *> that refer to alphanumeric group items, bit group items,
      *> national group items, strongly-typed group items, or
      *> variable-length groups". A group with a dynamic-length item is
      *> a variable-length group. FLD-A and FLD-D correspond, FLD-C and
      *> FLD-X do not. FLD-D takes the length of its sender. A move of
      *> the group as one item would change FLD-X.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CVLG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 FLD-C PIC X(2) VALUE "cc".
          05 FLD-A PIC X(3) VALUE "abc".
          05 FLD-D PIC X DYNAMIC LENGTH LIMIT IS 10.
       01 G2.
          05 FLD-X PIC X(2) VALUE "xx".
          05 FLD-D PIC X DYNAMIC LENGTH LIMIT IS 10.
          05 FLD-A PIC X(3) VALUE "---".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "12345" TO FLD-D OF G1
           MOVE "9" TO FLD-D OF G2
           MOVE CORRESPONDING G1 TO G2
           DISPLAY FLD-X OF G2 " " FLD-A OF G2 " [" FLD-D OF G2 "]"
           STOP RUN.
