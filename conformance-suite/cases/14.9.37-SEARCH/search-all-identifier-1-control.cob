      *>--- conformance-case
      *> id: search-all-identifier-1-control
      *> rules: [SR-14.9.37.3-1, SR-14.9.37.3-2, 2014-SR-14.9.34.2-1,
      *>    2002-SR-14.8.34.2-1, 1985-SR-VI.6.22.3-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of search-all-identifier-1-reference-modified,
      *> -subscripted and -no-indexed-phrase: identifier-1 of a SEARCH
      *> ALL statement is a table with the KEY phrase and the INDEXED
      *> phrase, written without a subscript and without a reference
      *> modifier. K is 3 in the third occurrence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SALLID1C.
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
           SEARCH ALL E
               AT END DISPLAY "NONE"
               WHEN K (IX) = 3 DISPLAY "HIT"
           END-SEARCH.
           DISPLAY "DONE".
           STOP RUN.
