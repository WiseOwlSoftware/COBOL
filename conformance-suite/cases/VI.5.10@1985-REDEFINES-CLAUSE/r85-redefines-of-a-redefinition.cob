      *>--- conformance-case
      *> id: r85-redefines-of-a-redefinition
      *> rules: [1985-SR-VI.5.10.3-8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.5.10.3 SR8: "Multiple redefinitions of the same
      *> character positions must all use the data-name of the entry
      *> that originally defined the area."
      *> C names B, and the entry that originally defined the area is
      *> A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C12.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A PIC X(2).
           05  B REDEFINES A PIC X(2).
           05  C REDEFINES B PIC X(2).
       PROCEDURE DIVISION.
       M.
           DISPLAY "RUN".
           STOP RUN.
