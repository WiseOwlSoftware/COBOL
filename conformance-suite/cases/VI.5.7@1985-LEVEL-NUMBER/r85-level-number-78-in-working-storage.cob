      *>--- conformance-case
      *> id: r85-level-number-78-in-working-storage
      *> rules: [1985-SR-VI.5.7.3-3, 1985-SR-IV.7.4-p6]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-level-number-78-in-working-storage-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.7.3 SR3: "Data description entries in the
      *> Working-Storage Section and Linkage Section must have
      *> level-numbers 01 through 49, 66, 77, or 88."
      *> §1985:IV.7.4 p6: "A level-number has a value taken from the set
      *> of values 01, 02, ... , 49, 66, 77, 88."
      *> The level-number of K is 78. Fails in a compiler that takes 78
      *> for the level-number of a constant and does not flag it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C24.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  V PIC X(20).
<<     78  K VALUE 5.
       PROCEDURE DIVISION.
       M.
           DISPLAY "RUN".
           STOP RUN.
