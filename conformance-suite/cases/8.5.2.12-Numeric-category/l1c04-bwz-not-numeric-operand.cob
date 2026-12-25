      *>--- conformance-case
      *> id: l1c04-bwz-not-numeric-operand
      *> rules: [GR-8.5.2.12-1, SR-8.8.1.1-p1, GR-13.18.8.4-2,
      *>    2014-GR-13.18.8.3-2, 2014-SR-8.8.1-p1,
      *>    2002-GR-13.16.8.3-2]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "the description of B, which makes it numeric-
      *>    edited, is in the source text"}
      *> control: l1c04-bwz-not-numeric-operand-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.8.4 GR2: "If the subject of the entry is described
      *> by its picture character-string as category numeric, the BLANK
      *> WHEN ZERO clause defines the item as numeric-edited."
      *> (§2002:13.16.8.3 GR2, §2014:13.18.8.3 GR2)
      *> §2023:8.8.1.1: "An arithmetic expression may be an identifier
      *> referencing a numeric data item". B is numeric-edited, so B +
      *> 1 is no arithmetic expression. A compiler that keeps the
      *> category numeric and blanks the item only when it stores a
      *> zero accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C04I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B PIC 9(3) BLANK WHEN ZERO.
       01  R PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 5 TO B
<<         COMPUTE R = B + 1
           IF R = 6
               DISPLAY "R IS 6"
           END-IF
           STOP RUN.
