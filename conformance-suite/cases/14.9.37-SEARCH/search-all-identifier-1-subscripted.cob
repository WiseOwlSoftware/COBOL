      *>--- conformance-case
      *> id: search-all-identifier-1-subscripted
      *> rules: [SR-14.9.37.3-2, 2014-SR-14.9.34.2-1,
      *>    2002-SR-14.8.34.2-1, 1985-SR-VI.6.22.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: search-all-identifier-1-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.37.3 SR2 (ALL FORMATS): "identifier-1 shall not be
      *> subscripted at the level for which the SEARCH is applicable"
      *> (§1985:VI.6.22.3 SR1: "In both formats 1 and 2, identifier-1
      *> must not be subscripted or reference modified"). E is in no
      *> other table, and the marked statement is of format 2. Fails if
      *> only the serial SEARCH is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SALLID1S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E OCCURS 4 TIMES ASCENDING KEY IS K
                   INDEXED BY IX.
               10  K PIC 99.
               10  V PIC XX.
       01  NOIX.
           05  NE OCCURS 4 TIMES ASCENDING KEY IS NK.
               10  NK PIC 99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "01AA02BB03CC04DD" TO T.
           MOVE "01020304" TO NOIX.
<<         SEARCH ALL E (IX)
               AT END DISPLAY "NONE"
               WHEN K (IX) = 3 DISPLAY "HIT"
           END-SEARCH.
           DISPLAY "DONE".
           STOP RUN.
