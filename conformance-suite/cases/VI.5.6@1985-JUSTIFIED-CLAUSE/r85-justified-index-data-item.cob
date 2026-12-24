      *>--- conformance-case
      *> id: r85-justified-index-data-item
      *> rules: [1985-SR-VI.5.6.3-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.5.6.3 SR4: "The JUSTIFIED clause must not be
      *> specified for an index data item."
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85JX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  J USAGE IS INDEX JUSTIFIED RIGHT.
       PROCEDURE DIVISION.
       M.
           DISPLAY "RUN".
           STOP RUN.
