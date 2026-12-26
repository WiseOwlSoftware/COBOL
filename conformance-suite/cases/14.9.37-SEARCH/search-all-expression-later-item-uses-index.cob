      *>--- conformance-case
      *> id: search-all-expression-later-item-uses-index
      *> rules: [2002-SR-14.8.34.2-8, 2014-SR-14.9.34.2-8,
      *>    SR-14.9.37.3-10]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control:
      *>    search-all-expression-later-item-uses-index-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.37.3 SR10 (§2014:14.9.34.2 SR8, §2002:14.8.34.2
      *> SR8): "identifiers specified in arithmetic-expression-1"
      *> shall be "neither referenced in the KEY phrase of the OCCURS
      *> clause associated with identifier-1 nor subscripted by the
      *> first index-name associated with identifier-1".
      *> The first identifier of the expression complies; the second,
      *> V (IX), is subscripted by the first index-name. A compiler
      *> that checks the leading identifier of the expression accepts
      *> the statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SALLXLI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 3 TIMES
               ASCENDING KEY IS K1
               INDEXED BY IX.
             10 K1 PIC 9.
             10 V  PIC 9.
             10 W  PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "11A43B70C" TO T
<<         SEARCH ALL E WHEN K1 (IX) = V (1) + V (IX)
                   DISPLAY "HIT " W (IX)
           END-SEARCH
           STOP RUN.
