      *>--- conformance-case
      *> id: search-all-expression-uses-index
      *> rules: [SR-14.9.37.3-10, 2014-SR-14.9.34.2-8,
      *>    2002-SR-14.8.34.2-8]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: search-all-two-conditions-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.37.3 SR10 (§2014:14.9.34.2 SR8, §2002:14.8.34.2 SR8):
      *> identifier-4 and the identifiers of both arithmetic expressions
      *> "shall be neither referenced in the KEY phrase of the OCCURS
      *> clause associated with identifier-1 nor subscripted by the first
      *> index-name associated with identifier-1". In
      *> arithmetic-expression-1 the item V is subscripted by the search
      *> index.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SALLEXP1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 3 TIMES
               ASCENDING KEY IS K1 K2
               INDEXED BY IX.
             10 K1 PIC 9.
                88 C1 VALUE 1.
             10 K2 PIC 9.
                88 C2 VALUE 2.
             10 K3 PIC 9.
                88 C3 VALUE 3.
             10 V  PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "123045607890" TO T
<<         SEARCH ALL E WHEN K1 (IX) = V (IX) + 1
                   AND K2 (IX) = 2
                   DISPLAY "HIT"
           END-SEARCH.
           STOP RUN.
