      *>--- conformance-case
      *> id: r85-search-varying-subscripted-by-its-index
      *> rules: [1985-SR-VI.6.22.3-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.6.22.3 SR2: "Identifier-2 may not be subscripted by
      *> the first (or only) index-name specified in the INDEXED BY
      *> phrase in the OCCURS clause associated with identifier-1."
      *> K is subscripted by IX, the first index-name of the table
      *> searched.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C49.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E OCCURS 3 INDEXED BY IX.
               10  K PIC 9.
       01  V PIC 99V9.
       PROCEDURE DIVISION.
       M.
           SET IX TO 1.
           SEARCH E VARYING K (IX) AT END DISPLAY "N"
               WHEN K (IX) = 2 DISPLAY "H".
           STOP RUN.
