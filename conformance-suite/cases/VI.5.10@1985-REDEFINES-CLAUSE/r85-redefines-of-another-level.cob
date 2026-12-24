      *>--- conformance-case
      *> id: r85-redefines-of-another-level
      *> rules: [1985-SR-VI.5.10.3-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.5.10.3 SR2: "The level-numbers of data-name-2 and the
      *> subject of the entry must be identical, but must not be 66 or
      *> 88."
      *> A is level 05 and B, the subject of the entry, level 10.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85RO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A.
               10  A1 PIC X(2).
               10  B REDEFINES A PIC X(2).
       PROCEDURE DIVISION.
       M.
           DISPLAY "RUN".
           STOP RUN.
