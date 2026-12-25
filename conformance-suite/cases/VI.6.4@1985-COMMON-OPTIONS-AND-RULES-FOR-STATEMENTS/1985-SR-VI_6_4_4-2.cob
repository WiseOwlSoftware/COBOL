      *>--- conformance-case
      *> id: 1985-SR-VI_6_4_4-2
      *> rules: [1985-SR-VI.6.4.4-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-VI_6_4_4-2-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.4.4 rule 2: "The composite of operands, which is a
      *> hypothetical data item resulting from the superimposition of
      *> specified operands in a statement aligned on their decimal
      *> points (...) must not contain more than 18 decimal digits."
      *> The 18 integer places of A and the decimal place of B make 19
      *> digits.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COMPT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9(18) VALUE 1.
       01  B PIC V9 VALUE 0.
       01  C PIC 9(18) VALUE 2.
       01  X PIC X(18).
       PROCEDURE DIVISION.
       P1.
<<         ADD A TO B.
           MOVE C TO X.
           DISPLAY X.
           STOP RUN.
