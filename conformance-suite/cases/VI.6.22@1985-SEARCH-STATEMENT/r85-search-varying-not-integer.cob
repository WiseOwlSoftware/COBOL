      *>--- conformance-case
      *> id: r85-search-varying-not-integer
      *> rules: [1985-SR-VI.6.22.3-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.6.22.3 SR2: "Identifier-2 must reference a data item
      *> described as USAGE IS INDEX or as a numeric elementary data
      *> item without any positions to the right of the assumed decimal
      *> point."
      *> V has a position to the right of the assumed decimal point.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C48.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E OCCURS 3 INDEXED BY IX.
               10  K PIC 9.
       01  V PIC 99V9.
       PROCEDURE DIVISION.
       M.
           SET IX TO 1.
           SEARCH E VARYING V AT END DISPLAY "N"
               WHEN K (IX) = 2 DISPLAY "H".
           STOP RUN.
