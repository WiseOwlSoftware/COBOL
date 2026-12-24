      *>--- conformance-case
      *> id: r85-redefines-of-an-item-with-occurs
      *> rules: [1985-SR-VI.5.10.3-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.5.10.3 SR5: "The data description entry for
      *> data-name-2 cannot contain an OCCURS clause."
      *> The entry of T, the data-name-2, contains OCCURS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C08.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  T PIC X(3) OCCURS 4.
           05  R REDEFINES T PIC X(3).
       PROCEDURE DIVISION.
       M.
           DISPLAY "RUN".
           STOP RUN.
