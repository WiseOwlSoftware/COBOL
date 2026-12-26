      *>--- conformance-case
      *> id: subordinate-items-of-two-type-declarations
      *> rules: [GR-8.5.3.1-p5, 2014-GR-8.5.3-p5, 2002-GR-8.5.3-p5]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The type
      *>    declarations and the MOVE are in the source text"}
      *> control: subordinate_items_of_one_type_declaration
      *> source-format: fixed
      *>---
      *> §2023:8.5.3.1 (§2014:8.5.3, §2002:8.5.3): two typed items are
      *> of the same type when "The items are described as subordinate
      *> items in equivalent type declarations", at the same position
      *> and with the same length. T1 and T2 have two type-names, so
      *> they are not equivalent, and G of the one and G of the other
      *> are not of the same type, though they have the same position,
      *> length and items. §2023:14.9.25.3 SR2 (§2014:14.9.24.2 SR2,
      *> §2002:14.8.24.2 SR2) asks for a sender of the same type.
      *> Fails if the items' positions and lengths are compared and the
      *> type declarations they stand in are not.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBTWOT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T1 TYPEDEF STRONG.
           05  G.
               10  X PIC X(4).
           05  Z PIC X.
       01  T2 TYPEDEF STRONG.
           05  G.
               10  X PIC X(4).
           05  Z PIC X.
       01  A TYPE T1.
       01  B TYPE T2.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCD" TO X OF A
           MOVE "WXYZ" TO X OF B
<<         MOVE G OF A TO G OF B
           DISPLAY X OF B
           STOP RUN.
