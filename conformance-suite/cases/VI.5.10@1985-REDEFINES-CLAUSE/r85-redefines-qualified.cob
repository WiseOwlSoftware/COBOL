      *>--- conformance-case
      *> id: r85-redefines-qualified
      *> rules: [1985-SR-VI.5.10.3-7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.5.10.3 SR7: "Data-name-2 must not be qualified"
      *> The clause names A OF G.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C11.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A PIC X(4).
           05  B REDEFINES A OF G PIC X(4).
       PROCEDURE DIVISION.
       M.
           DISPLAY "RUN".
           STOP RUN.
