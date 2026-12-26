      *>--- conformance-case
      *> id: r85-redefines-larger-below-level-01
      *> rules: [1985-SR-VI.5.10.3-6]
      *> flag: {kind: syntax, at: [85],
      *>    why: "both PICTURE clauses are in the text"}
      *> control: redefines_not_larger_below_level_1
      *> source-format: fixed
      *>---
      *> §1985:VI.5.10.3 SR6: "If the data item referenced by
      *> data-name-2 is either declared to be an external data record
      *> or is specified with a level-number other than 01, the number
      *> of character positions it contains must be greater than or
      *> equal to the number of character positions in the data item
      *> referenced by the subject of this entry."
      *> A is level 05 and holds four characters; B, which redefines it,
      *> holds five.
      *> Fails if the compiler lets the item be one character larger.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85RG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A PIC X(4).
<<         05  B REDEFINES A PIC X(5).
       PROCEDURE DIVISION.
       M.
           DISPLAY "RUN".
           STOP RUN.
