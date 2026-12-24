      *>--- conformance-case
      *> id: r85-initialize-of-an-index-data-item
      *> rules: [1985-SR-VI.6.17.3-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.6.17.3 SR5: "An index data item may not appear as an
      *> operand of an INITIALIZE statement."
      *> IX is an index data item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C40.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  IX USAGE INDEX.
       PROCEDURE DIVISION.
       M.
           INITIALIZE IX.
           STOP RUN.
