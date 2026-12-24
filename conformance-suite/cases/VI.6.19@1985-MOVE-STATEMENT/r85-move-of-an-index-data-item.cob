      *>--- conformance-case
      *> id: r85-move-of-an-index-data-item
      *> rules: [1985-SR-VI.6.19.3-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.6.19.3 SR4: "An index data item must not appear as an
      *> operand of a MOVE statement."
      *> IX is an index data item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C45.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  IX USAGE INDEX.
       01  A PIC A(5).
       PROCEDURE DIVISION.
       M.
           MOVE IX TO A.
           STOP RUN.
