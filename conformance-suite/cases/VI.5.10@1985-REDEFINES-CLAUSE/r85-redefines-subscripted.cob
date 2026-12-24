      *>--- conformance-case
      *> id: r85-redefines-subscripted
      *> rules: [1985-SR-VI.5.10.3-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.5.10.3 SR5: "In this case, the reference to
      *> data-name-2 in the REDEFINES clause may not be subscripted."
      *> A is subordinate to the table E, and the REDEFINES clause
      *> subscripts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C10.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E OCCURS 3 TIMES.
               10  A PIC X(4).
               10  B REDEFINES A (1) PIC X(4).
       PROCEDURE DIVISION.
       M.
           DISPLAY "RUN".
           STOP RUN.
