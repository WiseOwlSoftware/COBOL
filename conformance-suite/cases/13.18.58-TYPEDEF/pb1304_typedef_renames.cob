*>--- conformance-case
*> id: pb1304_typedef_renames
*> rules: [GR-13.18.58.4-1, 2014-GR-13.18.58.3-1, 2002-GR-13.16.56.3-1]
*> accept: {from: 2002}
*> source-format: free
*>---
      *> kb/Work PB1304 - §2002:13.16.56.3 GR1: "Subordinate data description entries, condition-name entries, and
      *>   RENAMES clauses are part of the type declaration of that type. The data-names of the items described in
      *>   these subordinate entries may be referenced only as subordinate items of groups defined using the
      *>   type-name. If there is more than one such group, qualification with the name of the group is
      *>   necessary."
      *> So the level-66 entries of T are part of T: each record defined with TYPE T has its OWN AB over its OWN
      *> A..B (§2002:13.16.43.3 GR2: "data-name-1 defines an alphanumeric group item that includes all elementary
      *> items starting with data-name-2") and its own AA (§2002:13.16.43.3 GR1: "all of the data attributes of
      *> data-name-2 become the data attributes of data-name-1"). R1 and R2 are level-01 records of the type, so
      *> a bare AB would be ambiguous and each reference qualifies AB and AA by its level-01 record, the only
      *> qualifier §2002:13.16.43.2 SR3 allows ("Data-name-1 may be qualified only by the names of the associated
      *> level 01, FD, CD, or SD entries"); the 66 entries end each record, as SR2 requires.
      *> The values are those the MOVEs store: R1 AB "XY" sets R1's A and B only; R2 is untouched until its own AB
      *> is written (the clones share nothing); AA of R1 is A (a PIC X(1), so a MOVE through it is visible in A).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1304A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF.
          05 A PIC X.
          05 B PIC X.
          66 AB RENAMES A THRU B.
          66 AA RENAMES A.
       01 R1 TYPE T.
       01 R2 TYPE T.
       PROCEDURE DIVISION.
       M1.
           MOVE "-" TO A OF R2
           MOVE "-" TO B OF R2
           MOVE "XY" TO AB OF R1
           DISPLAY A OF R1 B OF R1 A OF R2 B OF R2
           MOVE "PQ" TO AB OF R2
           MOVE "z" TO AA OF R1
           DISPLAY A OF R1 B OF R1 A OF R2 B OF R2
           DISPLAY "[" AB OF R1 "][" AB OF R2 "]"
           STOP RUN.
