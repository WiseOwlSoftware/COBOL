      *>--- conformance-case
      *> id: same_as_then_no_condition_name
      *> rules: [SR-13.18.49.3-2, 2014-SR-13.18.49.2-2,
      *>    2002-SR-13.16.47.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.49.3 SR2: "A data description entry that specifies
      *> the SAME AS clause shall not be immediately followed by a
      *> subordinate data description entry or level 88 entry."
      *> The control of l1c27-same-as-followed-by-88: the same program
      *> with the violation removed (no level-88 entry follows).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C065.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC 9 VALUE 1.
       01 W SAME AS E.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
