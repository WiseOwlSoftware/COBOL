      *>--- conformance-case
      *> id: r85-initialize-by-an-index-data-item
      *> rules: [1985-SR-VI.6.17.3-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.6.17.3 SR5: "An index data item may not appear as an
      *> operand of an INITIALIZE statement."
      *> IX is an index data item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C41.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  IX USAGE INDEX.
       01  G.
           05  N PIC 9(4).
       PROCEDURE DIVISION.
       M.
           INITIALIZE G REPLACING NUMERIC DATA BY IX.
           STOP RUN.
