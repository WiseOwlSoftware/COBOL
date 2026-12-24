      *>--- conformance-case
      *> id: r85-inspect-index-item
      *> rules: [1985-SR-VI.6.18.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.6.18.3 SR1: "Identifier-1 must reference either a
      *> group item or any category of elementary item described,
      *> implicitly or explicitly, as USAGE IS DISPLAY."
      *> V is an elementary item of another usage.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85IIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  V USAGE IS INDEX.
       01  C PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       M.
           INSPECT V TALLYING C FOR CHARACTERS.
           STOP RUN.
