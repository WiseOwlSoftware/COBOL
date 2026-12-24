      *>--- conformance-case
      *> id: r85-redefines-across-a-lower-level
      *> rules: [1985-SR-VI.5.10.3-10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.5.10.3 SR10: "No entry having a level-number
      *> numerically lower than the level-number of data-name-2 and the
      *> subject of the entry may occur between the data description
      *> entries of data-name-2 and the subject of the entry."
      *> A and B are both level 05, and the level 02 entry H2 lies
      *> between them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85RL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           02  H1.
               05  A PIC X(2).
           02  H2.
               05  B REDEFINES A PIC X(2).
       PROCEDURE DIVISION.
       M.
           DISPLAY "RUN".
           STOP RUN.
