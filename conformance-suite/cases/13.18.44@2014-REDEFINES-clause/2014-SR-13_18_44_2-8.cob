      *>--- conformance-case
      *> id: 2014-SR-13_18_44_2-8
      *> rules: [2014-SR-13.18.44.2-8, 2002-SR-13.16.42.2-9,
      *>    SR-13.18.44.3-8, 1985-SR-VI.5.10.3-6]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: redefines_a_level_77_item_not_larger
      *> source-format: fixed
      *>---
      *> §2014:13.18.44.2 SR8, §2002:13.16.42.2 SR9 and
      *> §2023:13.18.44.3 SR8: the redefining item shall not be larger
      *> "unless the data item referenced by data-name-2 has been
      *> specified with level number 1 and without the EXTERNAL
      *> clause". A has level number 77, not 1, so B is too large.
      *> §1985:VI.5.10.3 SR6 says it of an item "specified with a
      *> level-number other than 01".
      *> Fails if every item outside a group is exempt.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDL77L.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77 A PIC XX.
<<     77 B REDEFINES A PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
