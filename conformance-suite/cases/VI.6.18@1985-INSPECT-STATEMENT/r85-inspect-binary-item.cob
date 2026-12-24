      *>--- conformance-case
      *> id: r85-inspect-binary-item
      *> rules: [1985-SR-VI.6.18.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.6.18.3 SR1: "Identifier-1 must reference either a
      *> group item or any category of elementary item described,
      *> implicitly or explicitly, as USAGE IS DISPLAY."
      *> V is an elementary item of another usage.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85IBN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  V PIC 9(4) BINARY.
       01  C PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       M.
           INSPECT V TALLYING C FOR CHARACTERS.
           STOP RUN.
