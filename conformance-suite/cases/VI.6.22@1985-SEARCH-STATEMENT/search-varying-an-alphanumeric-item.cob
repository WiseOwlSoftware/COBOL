      *>--- conformance-case
      *> id: search-varying-an-alphanumeric-item
      *> rules: [1985-SR-VI.6.22.3-2, SR-14.9.37.3-5,
      *>    2014-SR-14.9.34.2-3, 2002-SR-14.8.34.2-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb211-search-varying-noninteger-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.22.3 SR2: "Identifier-2 must reference a data item
      *> described as USAGE IS INDEX or as a numeric elementary data
      *> item without any positions to the right of the assumed decimal
      *> point."
      *> §2023:14.9.37.3 SR5 (§2014:14.9.34.2 SR3, §2002:14.8.34.2 SR3)
      *> asks for "a data item whose usage is index or a data item that
      *> is an integer".
      *> V is alphanumeric: neither an index data item nor numeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRVALN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 3 INDEXED BY IX.
             10 K PIC 9.
       01 V PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "222" TO T
           SET IX TO 1.
<<         SEARCH E VARYING V AT END DISPLAY "NONE"
               WHEN K (IX) = 2 DISPLAY "HIT"
           END-SEARCH.
           STOP RUN.
