      *>--- conformance-case
      *> id: suite02-condition-name-and-data-name-flagged
      *> rules: [SR-8.3.2.2-p3, 2002-SR-8.3.1.1.1-p3,
      *>    2014-SR-8.3.1.1.1-p3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite02-condition-name-and-data-name-control
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1.1 (§2014:8.3.1.1.1, §2023:8.3.2.2): "Within a
      *> source element, a given user-defined word may be used as only
      *> one type of user-defined word with the following exceptions:"
      *> No exception names a condition-name. The line whose sequence
      *> number area reads << is the one violation, the data item X, a
      *> word the program also uses as a condition-name; it is legal at
      *> 85, where the same program is the 85 test of that rule. Its
      *> control suite02-condition-name-and-data-name-control is the
      *> program with the data item given another name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW3CND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R1.
           05  F PIC 9 VALUE 1.
               88  X VALUE 1.
       01  R2.
<<         05  X PIC 9 VALUE 7.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "MAIN".
           STOP RUN.
