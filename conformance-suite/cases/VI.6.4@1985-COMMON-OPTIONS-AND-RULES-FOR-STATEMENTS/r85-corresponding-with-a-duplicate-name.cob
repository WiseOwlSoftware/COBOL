      *>--- conformance-case
      *> id: r85-corresponding-with-a-duplicate-name
      *> rules: [1985-GR-VI.6.4.3-5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.4.3: "A pair of data items, one from D1 and one
      *> from D2 correspond if the following conditions exist".
      *> Condition 5: "The name of each data item which satisfies the
      *> above conditions must be unique after application of the
      *> implied qualifiers."
      *> G1 has two items named A, and no qualifier tells them apart: A
      *> does not correspond, in whichever of the two groups it stands
      *> twice. B does. MOVE G1 TO G2 leaves 3 in A and moves 4 to B;
      *> ADD leaves A and gives B 8; MOVE G2 TO G3, where A stands
      *> twice in the receiving group, moves the 8 alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85CDUP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  A PIC 9 VALUE 1.
           05  A PIC 9 VALUE 2.
           05  B PIC 9 VALUE 4.
       01  G2.
           05  A PIC 9 VALUE 3.
           05  B PIC 9 VALUE 5.
       01  G3.
           05  A PIC 9 VALUE 6.
           05  A PIC 9 VALUE 7.
           05  B PIC 9 VALUE 9.
       PROCEDURE DIVISION.
       P1.
           MOVE CORRESPONDING G1 TO G2.
           DISPLAY G2.
           ADD CORRESPONDING G1 TO G2.
           DISPLAY G2.
           MOVE CORRESPONDING G2 TO G3.
           DISPLAY G3.
           STOP RUN.
