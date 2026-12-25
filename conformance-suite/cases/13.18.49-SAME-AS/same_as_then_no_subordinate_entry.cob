      *>--- conformance-case
      *> id: same_as_then_no_subordinate_entry
      *> rules: [SR-13.18.49.3-2, 2014-SR-13.18.49.2-2,
      *>    2002-SR-13.16.47.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.49.3 SR2: "A data description entry that specifies
      *> the SAME AS clause shall not be immediately followed by a
      *> subordinate data description entry or level 88 entry."
      *> The control of l1c27-same-as-followed-by-subordinate: the same
      *> program with the violation removed (no subordinate entry
      *> follows).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C107.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E.
          05 E1 PIC X.
       01 W SAME AS E.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
