      *>--- conformance-case
      *> id: r85-end-program-name-reserved-word
      *> rules: [1985-SR-VI.2.4.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.2.4.3 SR1: "The program-name must conform to the
      *> rules for forming a user-defined word."
      *> MOVE is a reserved word, never a user-defined word. The
      *> PROGRAM-ID paragraph names the same characters, so the names
      *> agree and only their form is wrong.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MOVE.
       PROCEDURE DIVISION.
       M.
           STOP RUN.
       END PROGRAM MOVE.
