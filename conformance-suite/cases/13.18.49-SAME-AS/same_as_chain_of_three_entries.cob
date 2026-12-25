      *>--- conformance-case
      *> id: same_as_chain_of_three_entries
      *> rules: [SR-13.18.49.3-3, 2014-SR-13.18.49.2-3,
      *>    2002-SR-13.16.47.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.49.3 SR3: "Neither the description of data-name-1
      *> nor the description of any data items subordinate to the
      *> subject of the entry shall directly or indirectly contain a
      *> SAME AS clause that references the subject of the entry or any
      *> group item to which this entry is subordinate."
      *> The control of same-as-cycle-through-a-third-entry: the same
      *> program with the violation removed (the third entry describes
      *> an item of its own).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C200.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1 SAME AS B1.
       01 B1 SAME AS C1.
       01 C1 PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
