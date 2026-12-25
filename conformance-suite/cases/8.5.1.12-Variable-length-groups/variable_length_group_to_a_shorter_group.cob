      *>--- conformance-case
      *> id: variable_length_group_to_a_shorter_group
      *> rules: [SR-14.9.25.3-9, 2014-SR-14.9.24.2-9, SR-8.5.1.12.1-p2,
      *>    2014-GR-8.5.1.9-p2, GR-8.5.1.12.1-1, 2014-GR-8.5.1.9-1,
      *>    GR-8.5.1.12.2-p2, 2014-GR-8.5.1.9.1-p2]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:14.9.25.3 SR9 (§2014:14.9.24.2 SR9): if an operand of
      *> MOVE is a variable-length group, "these groups shall be
      *> compatible groups". "For each dynamic-capacity table in either
      *> group there is a corresponding table in the other group"
      *> (§2023:8.5.1.12.1 item 1, §2014:8.5.1.9). Only a table whose
      *> position "is beyond the last character of the shorter group"
      *> is treated as if a space-filled table corresponded to it
      *> (§2023:8.5.1.12.2, §2014:8.5.1.9.1).
      *> T2 begins after the second character, which is the last one of
      *> G1, so the groups are compatible and G1 takes X2. The control
      *> of the refusal of the same MOVE to a longer G1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VGM0.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  X1 PIC X(2) VALUE ALL "?".
       01  G2.
           05  X2 PIC X(2) VALUE "AB".
           05  T2 PIC X OCCURS DYNAMIC CAPACITY IN C2 FROM 1.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "C" TO T2 (1)
           MOVE G2 TO G1
           DISPLAY "[" X1 "]"
           STOP RUN.
