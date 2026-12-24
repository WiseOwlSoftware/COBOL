      *>--- conformance-case
      *> id: r85-end-program-name-digits
      *> rules: [1985-SR-VI.2.4.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.2.4.3 SR1: "The program-name must conform to the
      *> rules for forming a user-defined word."
      *> A program-name holds at least one letter; 123 holds none. The
      *> PROGRAM-ID paragraph names the same characters, so the names
      *> agree and only their form is wrong.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. 123.
       PROCEDURE DIVISION.
       M.
           STOP RUN.
       END PROGRAM 123.
