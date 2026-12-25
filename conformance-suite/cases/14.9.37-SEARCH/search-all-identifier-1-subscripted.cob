      *>--- conformance-case
      *> id: search-all-identifier-1-subscripted
      *> rules: [SR-14.9.37.3-2, 2002-SR-14.8.34.2-1,
      *>    2014-SR-14.9.34.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: search-all-identifier-1-subscripted-control
      *> source-format: fixed
      *>---
      *> §2014:14.9.34.2 SR1, under ALL FORMATS (§2002:14.8.34.2 SR1):
      *> "Identifier-1 shall not be subscripted or reference modified".
      *> §2023:14.9.37.3 SR2 says so of a subscript at the level for which the
      *> SEARCH is applicable, as IX is here. This is format 2, SEARCH
      *> ALL; pb443-search-identifier-1-subscripted has format 1.
      *> Fails if only the serial SEARCH refuses the subscript.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCHALL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E OCCURS 4 TIMES ASCENDING KEY IS K INDEXED BY IX.
               10  K PIC 99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "01020304" TO T.
           SET IX TO 1.
<<         SEARCH ALL E (IX)
               AT END DISPLAY "NOT FOUND"
               WHEN K (IX) = 03 DISPLAY "FOUND"
           END-SEARCH.
           STOP RUN.
